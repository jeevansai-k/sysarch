import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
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
    expect((await repo.tracks()).length, counts['parts']);
    expect((await repo.modules()).length, counts['modules']);
    final lessons = await repo.topics();
    expect(lessons.length, counts['lessons']);
    expect(lessons.where((l) => l.available).length, counts['lessonsWritten']);
    expect(await db.cards.count().getSingle(), counts['cards']);
    expect(await db.quizQuestions.count().getSingle(), counts['quizQuestions']);
    expect(await db.exercises.count().getSingle(), counts['exercises']);
    expect(await db.glossary.count().getSingle(), counts['glossary']);
    expect((await repo.info())!.contentVersion, manifest['contentVersion']);
    await db.close();
  });

  test('lessons are in course order and belong to their modules', () async {
    final db = await importedDb();
    final repo = ContentRepository(db);
    final modules = await repo.modules();
    final lessons = await repo.topics();
    final byId = {for (final l in lessons) l.id: l};
    var order = -1;
    for (final m in modules) {
      for (final id in m.lessonIds) {
        final l = byId[id]!;
        expect(l.moduleId, m.id);
        expect(l.code.startsWith('${m.code}.'), isTrue, reason: l.code);
        expect(l.order, greaterThan(order));
        order = l.order;
      }
    }
    await db.close();
  });

  test('every written lesson parses into sections with checks', () async {
    final db = await importedDb();
    final repo = ContentRepository(db);
    for (final t in (await repo.topics()).where((t) => t.available)) {
      final detail = (await repo.topic(t.id))!;
      expect(detail.sections, isNotEmpty, reason: t.id);
      expect(detail.module, isNotNull, reason: t.id);
      var checks = 0;
      void walk(List<ContentBlock> bs) {
        for (final b in bs) {
          if (b is CheckBlock) checks++;
          if (b is ListBlock) b.items.forEach(walk);
          if (b is CalloutBlock) walk(b.blocks);
        }
      }

      for (final s in detail.sections) {
        walk(s.blocks);
      }
      expect(checks, greaterThanOrEqualTo(2), reason: t.id);
    }
    await db.close();
  });

  test('module quiz questions load with explanations', () async {
    final db = await importedDb();
    final repo = ContentRepository(db);
    final withQuiz = (await repo.modules()).where((m) => m.hasQuiz).toList();
    expect(withQuiz, isNotEmpty);
    for (final m in withQuiz) {
      final qs = await repo.quizQuestions([m.id]);
      expect(qs.length, m.quizSize);
      for (final q in qs) {
        expect(q.answer, inInclusiveRange(0, q.options.length - 1));
      }
    }
    await db.close();
  });

  test('re-import keeps user data and notes in the search index', () async {
    final db = await importedDb();
    final progress = ProgressRepository(db);
    await progress.markRead(
      'how-to-study-system-design.overview',
      manual: true,
    );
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
    expect(await progress.readSections(), {
      'how-to-study-system-design.overview',
    });
    final hits = await db
        .customSelect(
          "SELECT ref_id FROM search_index WHERE search_index MATCH '\"behind\"' AND content_type = 'note'",
        )
        .get();
    expect(hits.single.read<String>('ref_id'), 'n1');
    await db.close();
  });

  test('search index covers lessons, cards and modules', () async {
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
    expect(await types('"retrieval"'), containsAll(['section', 'card']));
    expect(await types('"orientation" OR "course"'), isNotEmpty);
    await db.close();
  });
}
