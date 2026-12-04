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

  Future<bool> _exists(String table) async {
    final rows = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(table)],
    ).get();
    return rows.isNotEmpty;
  }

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
        // Content tables are disposable: rebuild them with the new columns.
        for (final t in allTables) {
          if (!contentTables.contains(t.actualTableName)) continue;
          await m.deleteTable(t.actualTableName);
          await m.createTable(t);
        }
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
          if (await _exists(t)) await customStatement('DELETE FROM $t');
        }
        if (await _exists('settings')) {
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
