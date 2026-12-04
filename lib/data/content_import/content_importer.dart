import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../db/app_database.dart';

/// Supported content schema (tool/content_pipeline `schemaVersion`).
const supportedContentSchema = 2;

class ContentImportException implements Exception {
  ContentImportException(this.message);
  final String message;
  @override
  String toString() => 'ContentImportException: $message';
}

/// Result of [ContentImporter.ensureImported].
enum ImportOutcome { upToDate, imported }

/// Imports bundled content (assets/content) into the content tables
/// (ADR-002). Runs in one transaction; user tables are never touched.
class ContentImporter {
  ContentImporter(
    this.db, {
    AssetBundle? bundle,
    this.assetRoot = 'assets/content',
    this.parseInBackground = true,
  }) : bundle = bundle ?? rootBundle;

  final AppDatabase db;
  final AssetBundle bundle;
  final String assetRoot;

  /// Parse JSON on a background isolate (default).
  final bool parseInBackground;

  Future<String?> installedVersion() async {
    final row = await (db.select(
      db.contentMeta,
    )..where((t) => t.key.equals('contentVersion'))).getSingleOrNull();
    return row?.value;
  }

  Future<ImportOutcome> ensureImported() async {
    final manifestText = await bundle.loadString(
      '$assetRoot/content_manifest.json',
      cache: false,
    );
    final manifest = jsonDecode(manifestText) as Map<String, Object?>;
    final schema = manifest['schemaVersion'] as int? ?? 0;
    if (schema != supportedContentSchema) {
      throw ContentImportException(
        'Unsupported content schema $schema (expected $supportedContentSchema)',
      );
    }
    final version = manifest['contentVersion'] as String;
    if (await installedVersion() == version) return ImportOutcome.upToDate;

    final files = (manifest['files'] as List).cast<String>();
    final raw = <String, String>{
      for (final f in files)
        f: await bundle.loadString('$assetRoot/$f', cache: false),
    };
    // JSON parsing and row building happen off the UI isolate.
    final parsed = parseInBackground
        ? await Isolate.run(() => _parse(raw))
        : _parse(raw);
    await _write(parsed, manifest);
    return ImportOutcome.imported;
  }

  Future<void> _write(_Parsed p, Map<String, Object?> manifest) async {
    final upstream = (manifest['upstream'] as Map?) ?? const {};
    await db.transaction(() async {
      for (final t in contentTables) {
        await db.customStatement('DELETE FROM $t');
      }
      await db.customStatement(
        "DELETE FROM search_index WHERE content_type <> 'note'",
      );
      await db.batch((b) {
        b.insertAll(db.tracks, p.tracks);
        b.insertAll(db.modules, p.modules);
        b.insertAll(db.topics, p.topics);
        b.insertAll(db.sections, p.sections);
        b.insertAll(db.contentImages, p.images);
        b.insertAll(db.cards, p.cards);
        b.insertAll(db.quizQuestions, p.quiz);
        b.insertAll(db.exercises, p.exercises);
        b.insertAll(db.glossary, p.glossary);
        b.insertAll(db.contentMeta, [
          ContentMetaCompanion.insert(
            key: 'contentVersion',
            value: manifest['contentVersion'] as String,
          ),
          ContentMetaCompanion.insert(
            key: 'schemaVersion',
            value: '${manifest['schemaVersion']}',
          ),
          ContentMetaCompanion.insert(
            key: 'upstreamCommit',
            value: '${upstream['commit'] ?? ''}',
          ),
          ContentMetaCompanion.insert(
            key: 'upstreamDate',
            value: '${upstream['commitDate'] ?? ''}',
          ),
        ]);
      });
      for (final s in p.search) {
        await db.customInsert(
          'INSERT INTO search_index(title, body, content_type, ref_id, topic_id) VALUES (?, ?, ?, ?, ?)',
          variables: [for (final v in s) Variable.withString(v)],
        );
      }
    });
  }
}

class _Parsed {
  final tracks = <TracksCompanion>[];
  final modules = <ModulesCompanion>[];
  final topics = <TopicsCompanion>[];
  final sections = <SectionsCompanion>[];
  final images = <ContentImagesCompanion>[];
  final cards = <CardsCompanion>[];
  final quiz = <QuizQuestionsCompanion>[];
  final exercises = <ExercisesCompanion>[];
  final glossary = <GlossaryCompanion>[];

  /// title, body, content_type, ref_id, topic_id
  final search = <List<String>>[];
}

_Parsed _parse(Map<String, String> raw) {
  final p = _Parsed();
  Object? j(String f) => jsonDecode(raw[f]!);

  for (final t in (j('tracks.json') as List).cast<Map<String, Object?>>()) {
    p.tracks.add(
      TracksCompanion.insert(
        id: t['id'] as String,
        title: t['title'] as String,
        icon: t['icon'] as String,
        tint: t['tint'] as String,
        isCore: t['core'] as bool,
        orderIndex: t['order'] as int,
        code: Value(t['code'] as String? ?? ''),
        summary: Value(t['summary'] as String? ?? ''),
      ),
    );
  }

  if (raw.containsKey('course.json')) {
    final course = j('course.json') as Map<String, Object?>;
    for (final m in (course['modules'] as List).cast<Map<String, Object?>>()) {
      p.modules.add(
        ModulesCompanion.insert(
          id: m['id'] as String,
          code: m['code'] as String,
          trackId: m['part'] as String,
          title: m['title'] as String,
          refs: Value(m['refs'] as String?),
          orderIndex: m['order'] as int,
          hasExercise: m['exercise'] as bool? ?? false,
          quizSize: m['quizSize'] as int? ?? 0,
          summaryJson: jsonEncode(m['summary'] ?? const []),
          lessonIdsJson: jsonEncode(m['lessons'] ?? const []),
        ),
      );
      p.search.add([
        m['title'] as String,
        _plain(m['summary'] as List? ?? const []),
        'module',
        m['id'] as String,
        '',
      ]);
    }
  }

  for (final f
      in raw.keys.where((k) => k.startsWith('topics/')).toList()..sort()) {
    final t = j(f) as Map<String, Object?>;
    final topicId = t['id'] as String;
    p.topics.add(
      TopicsCompanion.insert(
        id: topicId,
        trackId: t['track'] as String,
        title: t['title'] as String,
        summary: t['summary'] as String? ?? '',
        isCore: t['core'] as bool,
        orderIndex: t['order'] as int,
        words: t['words'] as int? ?? 0,
        estMinutes: t['estMinutes'] as int? ?? 1,
        sourceUrl: t['sourceUrl'] as String? ?? '',
        moduleId: Value(t['module'] as String? ?? ''),
        code: Value(t['code'] as String? ?? ''),
        available: Value(t['available'] as bool? ?? true),
        prereqJson: Value(jsonEncode(t['prereq'] ?? const [])),
      ),
    );
    if (t['available'] == false) continue;
    p.search.add([
      t['title'] as String,
      t['summary'] as String? ?? '',
      'topic',
      topicId,
      topicId,
    ]);
    final sections = (t['sections'] as List).cast<Map<String, Object?>>();
    for (var i = 0; i < sections.length; i++) {
      final s = sections[i];
      final blocks = s['blocks'] as List;
      p.sections.add(
        SectionsCompanion.insert(
          id: s['id'] as String,
          topicId: topicId,
          title: s['title'] as String,
          level: s['level'] as int,
          kind: s['kind'] as String,
          parentId: Value(s['parent'] as String?),
          orderIndex: i,
          words: s['words'] as int? ?? 0,
          blocksJson: jsonEncode(blocks),
        ),
      );
      final title = (s['level'] as int) == 0
          ? t['title'] as String
          : s['title'] as String;
      p.search.add([
        title,
        _plain(blocks),
        'section',
        s['id'] as String,
        topicId,
      ]);
      for (final fig in _figures(blocks)) {
        final caption = [
          fig['caption'],
          (fig['source'] as Map?)?['title'],
        ].whereType<String>().join(' — ');
        if (caption.isNotEmpty) {
          p.search.add([
            caption,
            fig['alt'] as String? ?? '',
            'image',
            s['id'] as String,
            topicId,
          ]);
        }
      }
    }
  }

  for (final img in (j('images.json') as List).cast<Map<String, Object?>>()) {
    p.images.add(
      ContentImagesCompanion.insert(
        id: img['id'] as String,
        file: img['file'] as String,
        width: img['width'] as int,
        height: img['height'] as int,
        avgColor: img['avgColor'] as String,
      ),
    );
  }

  for (final f
      in raw.keys.where((k) => k.startsWith('cards/')).toList()..sort()) {
    final deck = j(f) as Map<String, Object?>;
    for (final c in (deck['cards'] as List).cast<Map<String, Object?>>()) {
      final front = _plain(c['front'] as List);
      final back = _plain(c['back'] as List);
      p.cards.add(
        CardsCompanion.insert(
          id: c['id'] as String,
          deck: c['deck'] as String,
          origin: c['origin'] as String,
          derivedKind: Value(c['derivedKind'] as String?),
          topicId: Value(c['topic'] as String?),
          sectionId: Value(c['section'] as String?),
          exerciseId: Value(c['exercise'] as String?),
          orderIndex: c['order'] as int,
          frontJson: jsonEncode(c['front']),
          backJson: jsonEncode(c['back']),
          frontText: front,
          backText: back,
        ),
      );
      p.search.add([
        front,
        back,
        'card',
        c['id'] as String,
        c['topic'] as String? ?? '',
      ]);
    }
  }

  for (final f
      in raw.keys.where((k) => k.startsWith('quizzes/')).toList()..sort()) {
    final quiz = j(f) as Map<String, Object?>;
    final qs = (quiz['questions'] as List).cast<Map<String, Object?>>();
    for (var i = 0; i < qs.length; i++) {
      final q = qs[i];
      p.quiz.add(
        QuizQuestionsCompanion.insert(
          id: q['id'] as String,
          topicId: quiz['topic'] as String,
          kind: q['kind'] as String,
          promptJson: jsonEncode(q['prompt']),
          optionsJson: jsonEncode(q['options']),
          answer: q['answer'] as int,
          sourceSectionId: Value(q['source'] as String?),
          orderIndex: i,
          explanationJson: Value(jsonEncode(q['explanation'] ?? const [])),
          lessonId: Value(q['lesson'] as String?),
        ),
      );
    }
  }

  for (final f
      in raw.keys.where((k) => k.startsWith('exercises/')).toList()..sort()) {
    final e = j(f) as Map<String, Object?>;
    p.exercises.add(
      ExercisesCompanion.insert(
        id: e['id'] as String,
        kind: e['kind'] as String,
        title: e['title'] as String,
        orderIndex: e['order'] as int,
        coverImage: Value(e['coverImage'] as String?),
        relatedTopicsJson: jsonEncode(e['relatedTopics']),
        sourceUrl: e['sourceUrl'] as String? ?? '',
        problemJson: jsonEncode(e['problem']),
        stepsJson: jsonEncode(e['steps']),
        moduleId: Value(e['module'] as String?),
        rubricJson: Value(jsonEncode(e['rubric'] ?? const [])),
      ),
    );
    final steps = (e['steps'] as List).cast<Map<String, Object?>>();
    p.search.add([
      e['title'] as String,
      [
        _plain(e['problem'] as List),
        for (final s in steps) _plain(s['blocks'] as List),
      ].join('\n'),
      'exercise',
      e['id'] as String,
      '',
    ]);
  }

  for (final g in (j('glossary.json') as List).cast<Map<String, Object?>>()) {
    p.glossary.add(
      GlossaryCompanion.insert(
        id: g['id'] as String,
        term: g['term'] as String,
        definition: g['definition'] as String,
        sectionId: g['section'] as String,
      ),
    );
    p.search.add([
      g['term'] as String,
      g['definition'] as String,
      'glossary',
      g['id'] as String,
      (g['section'] as String).split('.').first,
    ]);
  }
  return p;
}

/// Plain text of a JSON block list (recursive).
String _plain(List blocks) {
  final out = StringBuffer();
  void spans(Object? list) {
    for (final s in (list as List? ?? const [])) {
      out.write((s as Map)['text'] ?? '');
    }
  }

  void walk(List bs) {
    for (final b in bs.cast<Map>()) {
      switch (b['type']) {
        case 'paragraph' || 'heading':
          spans(b['spans']);
        case 'list':
          for (final item in (b['items'] as List)) {
            walk(item as List);
          }
        case 'code':
          out.write(b['code']);
        case 'table':
          for (final c in (b['header'] as List)) {
            spans(c);
            out.write(' ');
          }
          for (final r in (b['rows'] as List)) {
            for (final c in (r as List)) {
              spans(c);
              out.write(' ');
            }
          }
        case 'figure':
          out.write(b['caption'] ?? '');
        case 'quote' || 'callout':
          walk(b['blocks'] as List);
        case 'check':
          walk(b['prompt'] as List);
          walk(b['explanation'] as List);
        case 'diagram':
          out.write(b['alt'] ?? '');
      }
      out.write('\n');
    }
  }

  walk(blocks);
  return out.toString().trim();
}

Iterable<Map> _figures(List blocks) sync* {
  for (final b in blocks.cast<Map>()) {
    if (b['type'] == 'figure') yield b;
    if (b['type'] == 'list') {
      for (final item in (b['items'] as List)) {
        yield* _figures(item as List);
      }
    }
    if (b['type'] == 'quote') yield* _figures(b['blocks'] as List);
  }
}
