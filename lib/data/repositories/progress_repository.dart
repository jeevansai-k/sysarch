import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/services/reading_rule.dart';
import '../db/app_database.dart';

/// Lesson reading facts: which sections are read, last visited place.
class ProgressRepository {
  ProgressRepository(this.db, {this.clock = const SystemClock()});
  final AppDatabase db;
  final Clock clock;

  Stream<Set<String>> watchReadSections() => db
      .select(db.sectionReads)
      .watch()
      .map((rows) => {for (final r in rows) r.sectionId});

  Future<Set<String>> readSections() async => {
    for (final r in await db.select(db.sectionReads).get()) r.sectionId,
  };

  /// Marks a section read. Returns false when it already was.
  Future<bool> markRead(String sectionId, {required bool manual}) async {
    return db.transaction(() async {
      final existing = await (db.select(
        db.sectionReads,
      )..where((t) => t.sectionId.equals(sectionId))).getSingleOrNull();
      if (existing != null) return false;
      final now = clock.now();
      await db
          .into(db.sectionReads)
          .insert(
            SectionReadsCompanion.insert(
              sectionId: sectionId,
              readAt: now,
              source: manual ? 'manual' : 'auto',
            ),
          );
      await _bumpActivity(now, sectionsRead: 1);
      return true;
    });
  }

  Future<void> markUnread(String sectionId) async {
    await (db.delete(
      db.sectionReads,
    )..where((t) => t.sectionId.equals(sectionId))).go();
  }

  Future<void> recordVisit(String topicId, String? sectionId) async {
    await db
        .into(db.topicVisits)
        .insertOnConflictUpdate(
          TopicVisitsCompanion.insert(
            topicId: topicId,
            sectionId: Value(sectionId),
            visitedAt: clock.now(),
          ),
        );
  }

  Future<TopicVisitRow?> lastVisit() =>
      (db.select(db.topicVisits)
            ..orderBy([(t) => OrderingTerm.desc(t.visitedAt)])
            ..limit(1))
          .getSingleOrNull();

  Stream<TopicVisitRow?> watchLastVisit() =>
      (db.select(db.topicVisits)
            ..orderBy([(t) => OrderingTerm.desc(t.visitedAt)])
            ..limit(1))
          .watchSingleOrNull();

  /// Study days (yyyy-MM-dd) with their activity, newest first.
  Stream<List<DailyActivityRow>> watchActivity() =>
      (db.select(db.dailyActivity)
            ..orderBy([(t) => OrderingTerm.desc(t.day)])
            ..limit(400))
          .watch();

  Future<void> addStudySeconds(int seconds) =>
      _bumpActivity(clock.now(), studySeconds: seconds);

  Future<void> _bumpActivity(
    DateTime at, {
    int sectionsRead = 0,
    int studySeconds = 0,
  }) async {
    final day = studyDayKey(at);
    await db.customStatement(
      'INSERT INTO daily_activity(day, sections_read, study_seconds) VALUES (?, ?, ?) '
      'ON CONFLICT(day) DO UPDATE SET sections_read = sections_read + excluded.sections_read, '
      'study_seconds = study_seconds + excluded.study_seconds',
      [day, sectionsRead, studySeconds],
    );
  }
}
