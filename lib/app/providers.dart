import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../data/content_import/content_importer.dart';
import '../data/db/app_database.dart';
import '../data/repositories/analytics_repository.dart';
import '../data/repositories/bookmarks_repository.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/notes_repository.dart';
import '../data/repositories/practice_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/review_repository.dart';
import '../data/repositories/search_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/models/content.dart';
import '../domain/models/note.dart';
import '../domain/services/course_progress.dart';
import '../domain/services/progress_calculator.dart';
import '../domain/services/streaks.dart';

/// Opened database; overridden in main() and in tests.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(ref.watch(databaseProvider)),
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Folder for images saved into notes; main() points it at app support.
final noteMediaDirProvider = Provider<Directory>(
  (ref) => Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}sysarch_note_media',
  ),
);

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(
    ref.watch(databaseProvider),
    mediaDir: ref.watch(noteMediaDirProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Every note, newest change first.
final notesProvider = StreamProvider<List<Note>>(
  (ref) => ref.watch(notesRepositoryProvider).watchAll(),
);

/// Notes belonging to one lesson.
final topicNotesProvider = StreamProvider.family<List<Note>, String>(
  (ref, topicId) => ref.watch(notesRepositoryProvider).watchForTopic(topicId),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// Settings loaded before the first frame (avoids a theme flash).
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> update(AppSettings Function(AppSettings) change) async {
    final next = change(state);
    if (next == state) return;
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Imports bundled content on first launch or after an app update.
final contentReadyProvider = FutureProvider<ImportOutcome>((ref) {
  return ContentImporter(ref.watch(databaseProvider)).ensureImported();
}, retry: (_, _) => null);

final tracksProvider = FutureProvider<List<Track>>((ref) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).tracks();
});

final topicsProvider = FutureProvider<List<TopicSummary>>((ref) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).topics();
});

final imagesProvider = FutureProvider<Map<String, ImageMeta>>((ref) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).images();
});

final contentInfoProvider = FutureProvider<ContentInfo?>((ref) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).info();
});

final topicDetailProvider = FutureProvider.family<TopicDetail?, String>((
  ref,
  id,
) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).topic(id);
});

final progressSectionsProvider = FutureProvider<Map<String, List<String>>>((
  ref,
) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).progressSections();
});

final readSectionsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(progressRepositoryProvider).watchReadSections(),
);

final lastVisitProvider = StreamProvider<TopicVisitRow?>(
  (ref) => ref.watch(progressRepositoryProvider).watchLastVisit(),
);

/// Progress for every topic plus the overall figure (plan.md §8.2).
class ProgressOverview {
  ProgressOverview({
    required this.topics,
    required this.byTopic,
    required this.readCount,
  });
  final List<TopicSummary> topics;
  final Map<String, TopicProgress> byTopic;
  final int readCount;

  TopicProgress of(String topicId) => byTopic[topicId] ?? TopicProgress.empty;

  Iterable<TopicSummary> get core => topics.where((t) => t.isCore);
  double get overall => ProgressCalculator.overall(core.map((t) => of(t.id)));
  int get coreCompleted =>
      core.where((t) => of(t.id).status == TopicStatus.completed).length;
}

final progressOverviewProvider = FutureProvider<ProgressOverview>((ref) async {
  final topics = await ref.watch(topicsProvider.future);
  final sections = await ref.watch(progressSectionsProvider.future);
  final read = await ref.watch(readSectionsProvider.future);
  final byTopic = <String, TopicProgress>{};
  for (final t in topics) {
    final ids = sections[t.id] ?? const [];
    final readHere = ids.where(read.contains).length;
    byTopic[t.id] = ProgressCalculator.topic(
      TopicProgressInput(
        sectionsTotal: ids.length,
        sectionsRead: readHere,
        hasActivity: readHere > 0,
      ),
    );
  }
  return ProgressOverview(
    topics: topics,
    byTopic: byTopic,
    readCount: read.length,
  );
});

// ---------------------------------------------------------------------------
// Course (parts → modules → lessons) and practice.
// ---------------------------------------------------------------------------

final practiceRepositoryProvider = Provider<PracticeRepository>(
  (ref) => PracticeRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final modulesProvider = FutureProvider<List<CourseModule>>((ref) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).modules();
});

final quizBestProvider = StreamProvider<Map<String, double>>(
  (ref) => ref.watch(practiceRepositoryProvider).watchBestScores(),
);

final exerciseStatusProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(practiceRepositoryProvider).watchExerciseStatuses(),
);

/// The course with the learner's progress.
final courseProvider = FutureProvider<CourseOverview>((ref) async {
  final parts = await ref.watch(tracksProvider.future);
  final modules = await ref.watch(modulesProvider.future);
  final lessons = await ref.watch(topicsProvider.future);
  final sections = await ref.watch(progressSectionsProvider.future);
  final read = await ref.watch(readSectionsProvider.future);
  final quiz = await ref.watch(quizBestProvider.future);
  final exercises = await ref.watch(exerciseStatusProvider.future);
  return CourseOverview(
    parts: parts,
    modules: modules,
    lessons: lessons,
    lessonSections: sections,
    readSections: read,
    quizBest: quiz,
    exerciseStatus: exercises,
  );
});

final moduleQuizProvider = FutureProvider.family<List<QuizQuestion>, String>((
  ref,
  moduleId,
) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).quizQuestions([moduleId]);
});

final exerciseProvider = FutureProvider.family<DesignExercise?, String>((
  ref,
  moduleId,
) async {
  await ref.watch(contentReadyProvider.future);
  return ref.watch(contentRepositoryProvider).exercise(moduleId);
});

/// Daily study activity, newest day first.
final activityProvider = StreamProvider<List<DailyActivityRow>>(
  (ref) => ref.watch(progressRepositoryProvider).watchActivity(),
);

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => ReviewRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Due/new counts and forecast; refreshes when cards or reading change.
final reviewSummaryProvider = StreamProvider<ReviewSummary>((ref) async* {
  await ref.watch(contentReadyProvider.future);
  final repo = ref.watch(reviewRepositoryProvider);
  final perDay = ref.watch(settingsProvider.select((s) => s.newCardsPerDay));
  await for (final _ in repo.watchChanges()) {
    yield await repo.summary(newPerDay: perDay);
  }
});

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final bookmarksRepositoryProvider = Provider<BookmarksRepository>(
  (ref) => BookmarksRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Every bookmark, newest first.
final bookmarksProvider = StreamProvider<List<Bookmark>>(
  (ref) => ref.watch(bookmarksRepositoryProvider).watchAll(),
);

/// Whether a lesson is saved.
final lessonSavedProvider = StreamProvider.family<bool, String>(
  (ref, topicId) => ref
      .watch(bookmarksRepositoryProvider)
      .watchIsSaved(BookmarksRepository.lesson, topicId),
);

/// Current and best streak, and the last seven study days.
final streakProvider = Provider<StreakSummary>((ref) {
  final rows = ref.watch(activityProvider).value;
  if (rows == null) return StreakSummary.empty;
  return StreakCalculator.compute([
    for (final r in rows)
      if (StreakCalculator.isActive(
        reviews: r.reviews,
        sectionsRead: r.sectionsRead,
        quizAnswers: r.quizAnswers,
        exercisesCompleted: r.exercisesCompleted,
      ))
        r.day,
  ], ref.watch(clockProvider).now());
});

/// Reviews in the last 30 days and how many were recalled (Good or Easy).
final retentionProvider = FutureProvider<({int total, int recalled})>((
  ref,
) async {
  await ref.watch(activityProvider.future);
  final since = ref
      .read(clockProvider)
      .now()
      .subtract(const Duration(days: 30));
  return ref.read(reviewRepositoryProvider).retention(since);
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Queues a coarse usage event if the learner opted in (plan.md §14).
Future<void> trackEvent(
  WidgetRef ref,
  String name, [
  Map<String, Object> props = const {},
]) => ref
    .read(analyticsRepositoryProvider)
    .track(name, props, consent: ref.read(settingsProvider).analyticsOn);
