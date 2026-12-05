import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/notes_repository.dart';
import 'package:sysarch/domain/models/note.dart';

import '../support/test_db.dart';

void main() {
  group('TextAnchor', () {
    test('round-trips through JSON', () {
      const a = TextAnchor(blockId: 's.x/0/1', start: 3, end: 9, text: 'abc"d');
      final decoded = TextAnchor.decodeAll(TextAnchor.encodeAll([a]));
      expect(decoded, [a]);
    });

    test('bad JSON decodes to no anchors', () {
      expect(TextAnchor.decodeAll('not json'), isEmpty);
      expect(TextAnchor.decodeAll(null), isEmpty);
    });

    test('resolves the stored range, then falls back to the text', () {
      const a = TextAnchor(blockId: 'b', start: 4, end: 9, text: 'quick');
      expect(a.resolveIn('The quick fox'), (4, 9));
      // Text moved (content edited): found by its words.
      expect(a.resolveIn('A very quick fox'), (7, 12));
      expect(a.resolveIn('A slow fox'), isNull);
    });
  });

  group('NotesRepository', () {
    late AppDatabase db;
    late Directory media;
    late FixedClock clock;
    late NotesRepository repo;

    setUp(() async {
      db = memoryDb();
      media = await Directory.systemTemp.createTemp('notes_media_test');
      clock = FixedClock(DateTime(2026, 12, 2, 9));
      repo = NotesRepository(db, mediaDir: media, clock: clock);
    });

    tearDown(() async {
      await db.close();
      if (await media.exists()) await media.delete(recursive: true);
    });

    test('a highlight keeps its anchors, quote and color', () async {
      final n = await repo.addHighlight(
        topicId: 'cache',
        sectionId: 'cache.overview',
        anchors: const [
          TextAnchor(
            blockId: 'cache.overview/0',
            start: 0,
            end: 5,
            text: 'Cache',
          ),
          TextAnchor(
            blockId: 'cache.overview/1',
            start: 2,
            end: 8,
            text: ' hits ',
          ),
        ],
        color: HighlightColor.green,
      );
      expect(n.kind, NoteKind.highlight);
      expect(n.quote, 'Cache\nhits');
      expect(n.anchors, hasLength(2));
      expect(n.color, HighlightColor.green);
      final forTopic = await repo.watchForTopic('cache').first;
      expect(forTopic.single.id, n.id);
      expect(await repo.watchForTopic('cdn').first, isEmpty);
    });

    test('editing updates the body, color and change time', () async {
      final n = await repo.addNote(topicId: 'cache', body: 'first');
      clock.value = DateTime(2026, 12, 3, 9);
      await repo.updateBody(n.id, 'second');
      await repo.updateColor(n.id, HighlightColor.purple);
      final updated = (await repo.byId(n.id))!;
      expect(updated.body, 'second');
      expect(updated.color, HighlightColor.purple);
      expect(updated.updatedAt, DateTime(2026, 12, 3, 9));
      expect(updated.createdAt, DateTime(2026, 12, 2, 9));
    });

    test('newest changes come first in the full list', () async {
      final a = await repo.addNote(body: 'a');
      clock.value = DateTime(2026, 12, 2, 10);
      final b = await repo.addNote(body: 'b');
      clock.value = DateTime(2026, 12, 2, 11);
      await repo.updateBody(a.id, 'a2');
      final all = await repo.watchAll().first;
      expect(all.map((n) => n.id), [a.id, b.id]);
    });

    test('a saved figure copies the image; delete removes it', () async {
      final bytes = Uint8List.fromList(List.generate(64, (i) => i));
      final n = await repo.addFigure(
        topicId: 'cache',
        sectionId: 'cache.overview',
        bytes: bytes,
        extension: 'webp',
        caption: 'Cache diagram',
        aspect: 1.5,
      );
      expect(n.kind, NoteKind.figure);
      expect(n.imagePath, endsWith('.webp'));
      final file = repo.imageFile(n.imagePath!);
      expect(await file.readAsBytes(), bytes);
      await repo.delete(n.id);
      expect(await repo.byId(n.id), isNull);
      expect(await file.exists(), isFalse);
    });

    test('attaching a new figure replaces and cleans up the old one', () async {
      final n = await repo.addNote(topicId: 'cache', body: 'see diagram');
      await repo.attachImage(
        n.id,
        bytes: Uint8List.fromList([1, 2, 3]),
        extension: 'webp',
        caption: 'one',
      );
      final first = (await repo.byId(n.id))!.imagePath!;
      await repo.attachImage(
        n.id,
        bytes: Uint8List.fromList([4, 5, 6]),
        extension: 'webp',
        caption: 'two',
      );
      final second = (await repo.byId(n.id))!;
      expect(second.imagePath, isNot(first));
      expect(second.imageCaption, 'two');
      expect(await repo.imageFile(first).exists(), isFalse);
      await repo.removeImage(n.id);
      final cleared = (await repo.byId(n.id))!;
      expect(cleared.hasImage, isFalse);
      expect(await repo.imageFile(second.imagePath!).exists(), isFalse);
      expect(cleared.body, 'see diagram');
    });

    test('never deletes files outside the media folder', () async {
      final outside = File('${media.parent.path}/sysarch_keep_me.txt');
      await outside.writeAsString('keep');
      addTearDown(() async {
        if (await outside.exists()) await outside.delete();
      });
      final n = await repo.addNote(body: 'x');
      await (db.update(db.notes)..where((t) => t.id.equals(n.id))).write(
        const NotesCompanion(imagePath: Value('../sysarch_keep_me.txt')),
      );
      await repo.delete(n.id);
      expect(await outside.exists(), isTrue);
    });

    test('notes are searchable through the full-text index', () async {
      await repo.addNote(body: 'Write-through caches trade latency');
      final rows = await db
          .customSelect(
            "SELECT ref_id FROM search_index WHERE search_index MATCH 'latency' "
            "AND content_type = 'note'",
          )
          .get();
      expect(rows, hasLength(1));
    });
  });

  test('upgrading a v1 database keeps existing notes', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE notes (
              id TEXT NOT NULL PRIMARY KEY,
              target_type TEXT NULL,
              target_id TEXT NULL,
              quote_text TEXT NULL,
              body TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )''');
          raw.execute(
            "INSERT INTO notes VALUES ('old', NULL, NULL, 'q', 'kept', 1, 1)",
          );
          raw.userVersion = 1;
        },
      ),
    );
    addTearDown(db.close);
    final media = await Directory.systemTemp.createTemp('notes_mig');
    addTearDown(() => media.delete(recursive: true));
    final repo = NotesRepository(db, mediaDir: media);
    final old = (await repo.byId('old'))!;
    expect(old.body, 'kept');
    expect(old.kind, NoteKind.note);
    expect(old.anchors, isEmpty);
    await repo.updateColor('old', HighlightColor.blue);
    expect((await repo.byId('old'))!.color, HighlightColor.blue);
  });

  group('undo and media cleanup', () {
    late AppDatabase db;
    late Directory media;
    late NotesRepository repo;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      media = await Directory.systemTemp.createTemp('sysarch_undo');
      repo = NotesRepository(
        db,
        mediaDir: media,
        clock: FixedClock(DateTime(2026, 12, 5)),
      );
    });
    tearDown(() async {
      await db.close();
      if (await media.exists()) await media.delete(recursive: true);
    });

    test(
      'removeForUndo keeps the image; restore brings the note back',
      () async {
        final n = await repo.addFigure(
          topicId: 't',
          sectionId: null,
          bytes: Uint8List.fromList([1, 2, 3]),
          extension: 'png',
          caption: 'Fig',
        );
        final row = await repo.removeForUndo(n.id);
        expect(await repo.byId(n.id), isNull);
        expect(await repo.imageFile(n.imagePath!).exists(), isTrue);
        await repo.restore(row!);
        final back = await repo.byId(n.id);
        expect(back?.imageCaption, 'Fig');
        expect(await repo.cleanOrphanMedia(), 0);
      },
    );

    test('cleanOrphanMedia removes files no note uses', () async {
      final n = await repo.addFigure(
        topicId: 't',
        sectionId: null,
        bytes: Uint8List.fromList([1]),
        extension: 'png',
        caption: 'Fig',
      );
      await repo.removeForUndo(n.id);
      expect(await repo.cleanOrphanMedia(), 1);
      expect(await repo.imageFile(n.imagePath!).exists(), isFalse);
      expect(await repo.removeForUndo('missing'), isNull);
    });
  });
}
