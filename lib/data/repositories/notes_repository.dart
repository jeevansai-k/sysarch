import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/models/note.dart';
import '../db/app_database.dart';

/// Highlights, written notes and saved figures. Images are copied into
/// [mediaDir] so a note keeps its picture even if lesson content changes.
class NotesRepository {
  NotesRepository(
    this.db, {
    required this.mediaDir,
    this.clock = const SystemClock(),
    Random? random,
  }) : _random = random ?? Random.secure();

  final AppDatabase db;
  final Directory mediaDir;
  final Clock clock;
  final Random _random;

  /// All notes, newest change first.
  Stream<List<Note>> watchAll() =>
      (db.select(db.notes)..orderBy([
            (t) => OrderingTerm.desc(t.updatedAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
          .watch()
          .map((rows) => rows.map(_toNote).toList());

  /// Notes for one lesson, in creation order.
  Stream<List<Note>> watchForTopic(String topicId) =>
      (db.select(db.notes)
            ..where((t) => t.topicId.equals(topicId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch()
          .map((rows) => rows.map(_toNote).toList());

  Future<Note?> byId(String id) async {
    final row = await (db.select(
      db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toNote(row);
  }

  Future<Note> addHighlight({
    required String topicId,
    required String? sectionId,
    required List<TextAnchor> anchors,
    HighlightColor color = HighlightColor.yellow,
    String body = '',
  }) => _insert(
    kind: NoteKind.highlight,
    topicId: topicId,
    sectionId: sectionId,
    quote: quoteOf(anchors),
    anchors: anchors,
    color: color,
    body: body,
  );

  Future<Note> addNote({
    String? topicId,
    String? sectionId,
    String body = '',
    String? quote,
  }) => _insert(
    kind: NoteKind.note,
    topicId: topicId,
    sectionId: sectionId,
    quote: quote,
    body: body,
  );

  /// Saves a lesson figure as its own note.
  Future<Note> addFigure({
    required String topicId,
    required String? sectionId,
    required Uint8List bytes,
    required String extension,
    required String caption,
    double? aspect,
    String body = '',
  }) async {
    final id = _newId();
    final file = await _writeImage(id, bytes, extension);
    return _insert(
      id: id,
      kind: NoteKind.figure,
      topicId: topicId,
      sectionId: sectionId,
      body: body,
      imagePath: file,
      imageCaption: caption,
      imageAspect: aspect,
    );
  }

  Future<void> updateBody(String id, String body) =>
      _update(id, NotesCompanion(body: Value(body)));

  Future<void> updateColor(String id, HighlightColor color) =>
      _update(id, NotesCompanion(color: Value(color.name)));

  /// Attaches (or replaces) a picture on an existing note.
  Future<void> attachImage(
    String id, {
    required Uint8List bytes,
    required String extension,
    required String caption,
    double? aspect,
  }) async {
    final old = await byId(id);
    if (old == null) return;
    final file = await _writeImage(
      '$id-${_random.nextInt(1 << 20).toRadixString(36)}',
      bytes,
      extension,
    );
    await _update(
      id,
      NotesCompanion(
        imagePath: Value(file),
        imageCaption: Value(caption),
        imageAspect: Value(aspect),
      ),
    );
    if (old.imagePath != null) await _deleteImage(old.imagePath!);
  }

  Future<void> removeImage(String id) async {
    final old = await byId(id);
    if (old?.imagePath == null) return;
    await _update(
      id,
      const NotesCompanion(
        imagePath: Value(null),
        imageCaption: Value(null),
        imageAspect: Value(null),
      ),
    );
    await _deleteImage(old!.imagePath!);
  }

  Future<void> delete(String id) async {
    final old = await byId(id);
    await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
    if (old?.imagePath != null) await _deleteImage(old!.imagePath!);
  }

  /// Deletes a note but keeps its image file so [restore] can undo it.
  /// Files left behind are removed by [cleanOrphanMedia].
  Future<NoteRow?> removeForUndo(String id) async {
    final row = await (db.select(
      db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
    return row;
  }

  /// Puts back a note removed with [removeForUndo].
  Future<void> restore(NoteRow row) =>
      db.into(db.notes).insert(row, mode: InsertMode.insertOrReplace);

  /// Deletes image files that no note refers to (after undo windows close).
  /// Returns how many were removed.
  Future<int> cleanOrphanMedia() async {
    if (!await mediaDir.exists()) return 0;
    final used = {
      for (final r in await db.select(db.notes).get())
        if (r.imagePath != null) r.imagePath!,
    };
    var removed = 0;
    await for (final e in mediaDir.list()) {
      if (e is! File) continue;
      final name = e.uri.pathSegments.last;
      if (used.contains(name)) continue;
      await _deleteImage(name);
      removed++;
    }
    return removed;
  }

  /// Absolute path of a note's image file.
  File imageFile(String fileName) => File(_join(fileName));

  static String quoteOf(List<TextAnchor> anchors) =>
      anchors.map((a) => a.text.trim()).where((t) => t.isNotEmpty).join('\n');

  // ---------------------------------------------------------------------

  Future<Note> _insert({
    String? id,
    required NoteKind kind,
    String? topicId,
    String? sectionId,
    String? quote,
    List<TextAnchor> anchors = const [],
    HighlightColor? color,
    String body = '',
    String? imagePath,
    String? imageCaption,
    double? imageAspect,
  }) async {
    final now = clock.now();
    final noteId = id ?? _newId();
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            id: noteId,
            body: body,
            createdAt: now,
            updatedAt: now,
            kind: Value(kind.name),
            topicId: Value(topicId),
            sectionId: Value(sectionId),
            quoteText: Value(quote),
            anchors: Value(
              anchors.isEmpty ? null : TextAnchor.encodeAll(anchors),
            ),
            color: Value(color?.name),
            imagePath: Value(imagePath),
            imageCaption: Value(imageCaption),
            imageAspect: Value(imageAspect),
          ),
        );
    return (await byId(noteId))!;
  }

  Future<void> _update(String id, NotesCompanion change) async {
    await (db.update(db.notes)..where((t) => t.id.equals(id))).write(
      change.copyWith(updatedAt: Value(clock.now())),
    );
  }

  Future<String> _writeImage(
    String stem,
    Uint8List bytes,
    String extension,
  ) async {
    await mediaDir.create(recursive: true);
    final ext = extension.replaceAll('.', '').toLowerCase();
    final name = '$stem.${ext.isEmpty ? 'img' : ext}';
    await File(_join(name)).writeAsBytes(bytes, flush: true);
    return name;
  }

  Future<void> _deleteImage(String fileName) async {
    // Only ever delete plain file names inside the media folder.
    if (fileName.contains('/') || fileName.contains('\\')) return;
    final f = File(_join(fileName));
    try {
      if (await f.exists()) await f.delete();
    } on FileSystemException {
      // A leftover file is harmless; the row is already gone.
    }
  }

  String _join(String name) => '${mediaDir.path}${Platform.pathSeparator}$name';

  String _newId() {
    final t = clock.now().microsecondsSinceEpoch.toRadixString(36);
    final r = _random.nextInt(1 << 30).toRadixString(36).padLeft(6, '0');
    return 'n$t$r';
  }

  Note _toNote(NoteRow r) => Note(
    id: r.id,
    kind: NoteKind.parse(r.kind),
    body: r.body,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    topicId: r.topicId,
    sectionId: r.sectionId,
    quote: r.quoteText,
    anchors: TextAnchor.decodeAll(r.anchors),
    color: HighlightColor.parse(r.color),
    imagePath: r.imagePath,
    imageCaption: r.imageCaption,
    imageAspect: r.imageAspect,
  );
}
