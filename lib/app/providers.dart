import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../data/content_import/content_importer.dart';
import '../data/db/app_database.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/notes_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/models/content.dart';
import '../domain/models/note.dart';
import '../domain/services/progress_calculator.dart';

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
