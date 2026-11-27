import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/data/content_import/content_importer.dart';
import 'package:sysarch/data/repositories/content_repository.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/domain/models/blocks.dart';

import '../support/file_bundle.dart';
import '../support/test_db.dart';

void main() {
  final manifest = jsonDecode(
    File('assets/content/content_manifest.json').readAsStringSync(),
  ) as Map;
  final counts = (manifest['counts'] as Map).cast<String, int>();

  test('imports every bundled item and is idempotent', () async {
    final db = memoryDb();
    final importer = ContentImporter(db, bundle: FileAssetBundle());
    expect(await importer.ensureImported(), ImportOutcome.imported);
    expect(await importer.ensureImported(), ImportOutcome.upToDate);

    final repo = ContentRepository(db);
    expect((await repo.tracks()).length, counts['tracks']);
    final topics = await repo.topics();
    expect(topics.length, counts['topics']);
    final lessonSections =
        await (db.select(db.sections)..where(
              (s) =>
                  s.kind.equals('furtherReading').not() &
                  s.words.isBiggerThanValue(0),
            ))
            .get();
    expect(
      topics.fold<int>(0, (a, t) => a + t.sectionCount),
      lessonSections.length,
    );
    expect(await db.sections.count().getSingle(), counts['sections']);
    expect(
      await db.cards.count().getSingle(),
      counts['cardsAnki']! + counts['cardsDerived']!,
    );
    expect(await db.quizQuestions.count().getSingle(), counts['quizQuestions']);
    expect(await db.exercises.count().getSingle(), counts['exercises']);
    expect((await repo.images()).length, counts['images']);
    expect((await repo.info())!.contentVersion, manifest['contentVersion']);
    await db.close();
  });

  test(
    'every section parses into blocks; figures reference known images',
    () async {
      final db = await importedDb();
      final repo = ContentRepository(db);
      final images = await repo.images();
      var figures = 0;
      for (final t in await repo.topics()) {
        final detail = (await repo.topic(t.id))!;
        expect(detail.sections, isNotEmpty, reason: t.id);
        for (final s in detail.sections) {
          void walk(List<ContentBlock> bs) {
            for (final b in bs) {
              if (b is FigureBlock && b.imageId != null) {
                figures++;
                expect(
                  images.containsKey(b.imageId),
                  isTrue,
                  reason: '${s.id} → ${b.imageId}',
                );
                expect(
                  File('assets/content/images/${b.imageId}.webp').existsSync(),
                  isTrue,
                );
              }
              if (b is ListBlock) b.items.forEach(walk);
              if (b is QuoteBlock) walk(b.blocks);
            }
          }

          walk(s.blocks);
        }
      }
      expect(figures, greaterThan(20));
      await db.close();
    },
  );

  test('re-import keeps user data and notes in the search index', () async {
    final db = await importedDb();
    final progress = ProgressRepository(db);
    await progress.markRead('cache.overview', manual: true);
    await db.customStatement(
      "INSERT INTO notes(id, body, created_at, updated_at) VALUES ('n1', 'remember write-behind', 0, 0)",
    );
    // Force a re-import.
    await db.customStatement(
      "UPDATE content_meta SET value = 'old' WHERE key = 'contentVersion'",
    );
    expect(
      await ContentImporter(db, bundle: FileAssetBundle()).ensureImported(),
      ImportOutcome.imported,
    );
    expect(await progress.readSections(), {'cache.overview'});
    final hits = await db
        .customSelect(
          "SELECT ref_id FROM search_index WHERE search_index MATCH '\"behind\"' AND content_type = 'note'",
        )
        .get();
    expect(hits.single.read<String>('ref_id'), 'n1');
    await db.close();
  });

  test('search index covers lessons, cards and glossary', () async {
    final db = await importedDb();
    Future<Set<String>> types(String q) async => {
      for (final r
          in await db
              .customSelect(
                'SELECT content_type FROM search_index WHERE search_index MATCH ?',
                variables: [Variable(q)],
              )
              .get())
        r.read<String>('content_type'),
    };
    expect(await types('"sharding"'), containsAll(['section', 'card']));
    expect(await types('"cache"*'), contains('glossary'));
    await db.close();
  });
}
