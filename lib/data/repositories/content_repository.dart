import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/blocks.dart';
import '../../domain/models/content.dart';
import '../db/app_database.dart';

/// Read-only access to imported lesson content.
class ContentRepository {
  ContentRepository(this.db);
  final AppDatabase db;

  Track _track(TrackRow r) => Track(
    id: r.id,
    title: r.title,
    icon: r.icon,
    tint: r.tint,
    isCore: r.isCore,
    order: r.orderIndex,
    code: r.code,
    summary: r.summary,
  );

  CourseModule _module(ModuleRow r) => CourseModule(
    id: r.id,
    code: r.code,
    trackId: r.trackId,
    title: r.title,
    order: r.orderIndex,
    hasExercise: r.hasExercise,
    quizSize: r.quizSize,
    summary: ContentBlock.listFromJson(jsonDecode(r.summaryJson)),
    lessonIds: (jsonDecode(r.lessonIdsJson) as List).cast<String>(),
    refs: r.refs,
  );

  /// All course modules in order.
  Future<List<CourseModule>> modules() async {
    final rows = await (db.select(
      db.modules,
    )..orderBy([(t) => OrderingTerm.asc(t.orderIndex)])).get();
    return rows.map(_module).toList();
  }

  Future<CourseModule?> module(String id) async {
    final r = await (db.select(
      db.modules,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _module(r);
  }

  QuizQuestion _question(QuizQuestionRow r) => QuizQuestion(
    id: r.id,
    moduleId: r.topicId,
    prompt: ContentBlock.listFromJson(jsonDecode(r.promptJson)),
    options: (jsonDecode(r.optionsJson) as List).cast<String>(),
    answer: r.answer,
    explanation: ContentBlock.listFromJson(jsonDecode(r.explanationJson)),
    lessonId: r.lessonId,
  );

  /// Quiz questions for the given modules, in module then question order.
  Future<List<QuizQuestion>> quizQuestions(List<String> moduleIds) async {
    final rows =
        await (db.select(db.quizQuestions)
              ..where((q) => q.topicId.isIn(moduleIds))
              ..orderBy([
                (q) => OrderingTerm.asc(q.topicId),
                (q) => OrderingTerm.asc(q.orderIndex),
              ]))
            .get();
    final order = {for (var i = 0; i < moduleIds.length; i++) moduleIds[i]: i};
    final qs = rows.map(_question).toList()
      ..sort((a, b) => order[a.moduleId]!.compareTo(order[b.moduleId]!));
    return qs;
  }

  /// The design exercise of a module, if it has one.
  Future<DesignExercise?> exercise(String moduleId) async {
    final r = await (db.select(
      db.exercises,
    )..where((e) => e.moduleId.equals(moduleId))).getSingleOrNull();
    if (r == null) return null;
    return DesignExercise(
      id: r.id,
      moduleId: moduleId,
      title: r.title,
      problem: ContentBlock.listFromJson(jsonDecode(r.problemJson)),
      steps: [
        for (final s in (jsonDecode(r.stepsJson) as List).cast<Map>())
          ExerciseStep(
            id: s['id'] as String,
            title: s['title'] as String,
            prompt: ContentBlock.listFromJson(s['blocks']),
            model: ContentBlock.listFromJson(s['model']),
          ),
      ],
      rubric: (jsonDecode(r.rubricJson) as List).cast<String>(),
    );
  }

  Future<List<Track>> tracks() async {
    final rows = await (db.select(
      db.tracks,
    )..orderBy([(t) => OrderingTerm.asc(t.orderIndex)])).get();
    return rows.map(_track).toList();
  }

  /// Topics with their lesson-section counts (sections that count towards
  /// progress: not further reading, not empty).
  Future<List<TopicSummary>> topics() async {
    final rows = await db
        .customSelect(
          'SELECT t.*, (SELECT COUNT(*) FROM sections s WHERE s.topic_id = t.id '
          "AND s.kind <> 'furtherReading' AND s.words > 0) AS lesson_sections "
          'FROM topics t ORDER BY t.order_index',
          readsFrom: {db.topics, db.sections},
        )
        .get();
    return [
      for (final r in rows)
        _summary(db.topics.map(r.data), r.read<int>('lesson_sections')),
    ];
  }

  TopicSummary _summary(TopicRow t, int sectionCount) => TopicSummary(
    id: t.id,
    trackId: t.trackId,
    title: t.title,
    summary: t.summary,
    isCore: t.isCore,
    order: t.orderIndex,
    estMinutes: t.estMinutes,
    sectionCount: sectionCount,
    code: t.code,
    moduleId: t.moduleId,
    available: t.available,
  );

  Future<TopicDetail?> topic(String id) async {
    final t = await (db.select(
      db.topics,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (t == null) return null;
    final track = await (db.select(
      db.tracks,
    )..where((x) => x.id.equals(t.trackId))).getSingle();
    final rows =
        await (db.select(db.sections)
              ..where((x) => x.topicId.equals(id))
              ..orderBy([(x) => OrderingTerm.asc(x.orderIndex)]))
            .get();
    final sections = [
      for (final s in rows)
        Section(
          id: s.id,
          topicId: s.topicId,
          title: s.title,
          level: s.level,
          kind: SectionKind.parse(s.kind),
          words: s.words,
          parentId: s.parentId,
          blocks: ContentBlock.listFromJson(jsonDecode(s.blocksJson)),
        ),
    ];
    final prereqIds = (jsonDecode(t.prereqJson) as List).cast<String>();
    final prereqRows = prereqIds.isEmpty
        ? const <TopicRow>[]
        : await (db.select(
            db.topics,
          )..where((x) => x.id.isIn(prereqIds))).get();
    final byId = {for (final r in prereqRows) r.id: r};
    return TopicDetail(
      summary: _summary(t, sections.where((s) => s.countsForProgress).length),
      track: _track(track),
      sections: sections,
      sourceUrl: t.sourceUrl,
      module: t.moduleId.isEmpty ? null : await module(t.moduleId),
      prereq: [
        for (final id in prereqIds)
          if (byId[id] case final r?) (id: r.id, code: r.code, title: r.title),
      ],
    );
  }

  /// Progress-relevant section facts for every topic: topicId → section IDs
  /// that count for progress.
  Future<Map<String, List<String>>> progressSections() async {
    final rows =
        await (db.select(db.sections)..where(
              (s) =>
                  s.kind.equals('furtherReading').not() &
                  s.words.isBiggerThanValue(0),
            ))
            .get();
    final out = <String, List<String>>{};
    for (final r in rows) {
      out.putIfAbsent(r.topicId, () => []).add(r.id);
    }
    return out;
  }

  Future<Map<String, ImageMeta>> images() async {
    final rows = await db.select(db.contentImages).get();
    return {
      for (final r in rows)
        r.id: ImageMeta(
          id: r.id,
          file: r.file,
          width: r.width,
          height: r.height,
          avgColor: parseHexColor(r.avgColor),
        ),
    };
  }

  Future<ContentInfo?> info() async {
    final rows = await db.select(db.contentMeta).get();
    if (rows.isEmpty) return null;
    final m = {for (final r in rows) r.key: r.value};
    return ContentInfo(
      contentVersion: m['contentVersion'] ?? '',
      upstreamCommit: m['upstreamCommit'] ?? '',
      upstreamDate: m['upstreamDate'] ?? '',
    );
  }

  /// Section titles for a topic (used for "Continue reading").
  Future<String?> sectionTitle(String sectionId) async {
    final s = await (db.select(
      db.sections,
    )..where((x) => x.id.equals(sectionId))).getSingleOrNull();
    return s?.title;
  }
}
