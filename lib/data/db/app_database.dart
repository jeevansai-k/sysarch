import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Content tables (re-imported on content upgrades).
const contentTables = [
  'content_meta',
  'tracks',
  'modules',
  'topics',
  'sections',
  'content_images',
  'cards',
  'quiz_questions',
  'exercises',
  'glossary',
];

@DriftDatabase(
  tables: [
    ContentMeta,
    Tracks,
    Modules,
    Topics,
    Sections,
    ContentImages,
    Cards,
    QuizQuestions,
    Exercises,
    Glossary,
    CardStates,
    ReviewLog,
    SectionReads,
    TopicVisits,
    QuizAttempts,
    ExerciseProgress,
    Bookmarks,
    Notes,
    DailyActivity,
    RecentSearches,
    Settings,
    AnalyticsQueue,
  ],
  include: {'search.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Bump with every user-table change and add a step to [migration].
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v2: Notes feature (highlights, anchors, saved figures).
        await m.addColumn(notes, notes.kind);
        await m.addColumn(notes, notes.topicId);
        await m.addColumn(notes, notes.sectionId);
        await m.addColumn(notes, notes.anchors);
        await m.addColumn(notes, notes.color);
        await m.addColumn(notes, notes.imagePath);
        await m.addColumn(notes, notes.imageCaption);
        await m.addColumn(notes, notes.imageAspect);
      }
      if (from < 3) {
        // v3: the course replaces the System Design Primer content.
        await m.createTable(modules);
        await m.addColumn(tracks, tracks.code);
        await m.addColumn(tracks, tracks.summary);
        await m.addColumn(topics, topics.moduleId);
        await m.addColumn(topics, topics.code);
        await m.addColumn(topics, topics.available);
        await m.addColumn(topics, topics.prereqJson);
        await m.addColumn(quizQuestions, quizQuestions.explanationJson);
        await m.addColumn(quizQuestions, quizQuestions.lessonId);
        await m.addColumn(exercises, exercises.moduleId);
        await m.addColumn(exercises, exercises.rubricJson);
        // Progress tied to the old lessons cannot carry over. Notes keep
        // their quoted text; settings and study history stay.
        for (final t in const [
          'section_reads',
          'topic_visits',
          'card_states',
          'review_log',
          'quiz_attempts',
          'exercise_progress',
          'bookmarks',
        ]) {
          await customStatement('DELETE FROM $t');
        }
        await customStatement('DELETE FROM content_meta');
        if (from >= 1) {
          await customStatement(
            'INSERT OR REPLACE INTO settings(key, value) '
            "VALUES ('courseUpgradeNotice', 'pending')",
          );
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
