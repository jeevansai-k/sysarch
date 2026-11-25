import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class AnkiNote {
  AnkiNote({
    required this.noteId,
    required this.guid,
    required this.fields,
    required this.tags,
  });
  final int noteId;
  final String guid;
  final List<String> fields;
  final String tags;

  /// Stable card ID derived from the Anki note guid.
  String get cardId =>
      'anki-${sha256.convert(utf8.encode(guid)).toString().substring(0, 16)}';
}

/// Reads notes from an `.apkg` (zip containing a SQLite collection).
List<AnkiNote> readApkg(String path) {
  final archive = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
  final entry =
      archive.findFile('collection.anki21') ??
      archive.findFile('collection.anki2');
  if (entry == null) {
    throw StateError('$path has no collection.anki2(1)');
  }
  final tmp = Directory.systemTemp.createTempSync('sysarch_anki_');
  try {
    final dbPath = p.join(tmp.path, 'collection.sqlite');
    File(dbPath).writeAsBytesSync(entry.content);
    final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
    try {
      return [
        for (final row in db.select(
          'SELECT id, guid, flds, tags FROM notes ORDER BY id',
        ))
          AnkiNote(
            noteId: row['id'] as int,
            guid: row['guid'] as String,
            fields: (row['flds'] as String).split('\x1f'),
            tags: (row['tags'] as String).trim(),
          ),
      ];
    } finally {
      db.close();
    }
  } finally {
    tmp.deleteSync(recursive: true);
  }
}
