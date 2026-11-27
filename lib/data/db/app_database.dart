import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Content tables (re-imported on content upgrades).
const contentTables = [
  'content_meta',
  'tracks',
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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
