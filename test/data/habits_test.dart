import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/practice_repository.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/review_repository.dart';
import 'package:sysarch/domain/services/sm2.dart';

import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  final clock = FixedClock(DateTime(2026, 12, 2, 10));
  setUp(() async => db = await importedDb());
  tearDown(() => db.close());

  Future<DailyActivityRow?> today() => (db.select(
    db.dailyActivity,
  )..where((d) => d.day.equals('2026-12-02'))).getSingleOrNull();

  test('a finished quiz counts its answers toward the day', () async {
    await PracticeRepository(db, clock: clock).saveAttempt(
      key: 'm1',
      startedAt: clock.now(),
      score: 0.5,
      answers: {'q1': 0, 'q2': 1, 'q3': 2},
    );
    expect((await today())!.quizAnswers, 3);
  });

  test('an exercise counts once, when first completed', () async {
    final repo = PracticeRepository(db, clock: clock);
    const done = ExerciseState(
      status: 'completed',
      notes: {},
      revealed: {},
      rubric: {},
    );
    await repo.saveExercise(
      'e1',
      const ExerciseState(
        status: 'in_progress',
        notes: {},
        revealed: {},
        rubric: {},
      ),
    );
    expect((await today())?.exercisesCompleted ?? 0, 0);
    await repo.saveExercise('e1', done);
    await repo.saveExercise('e1', done);
    expect((await today())!.exercisesCompleted, 1);
  });

  test('due times and recall come from scheduled cards and reviews', () async {
    final review = ReviewRepository(db, clock: clock);
    expect(await review.dueTimes(), isEmpty);
    expect(await review.retention(DateTime(2026, 11, 1)), (
      total: 0,
      recalled: 0,
    ));
    await ProgressRepository(
      db,
      clock: clock,
    ).markRead('how-to-study-system-design.overview', manual: true);
    final cards = await review.session(newPerDay: 15);
    await review.rate(cards[0], Rating.good);
    await review.rate(cards[1], Rating.easy);
    await review.rate(cards[2], Rating.again);
    final due = await review.dueTimes();
    expect(due, hasLength(3));
    expect(await review.retention(DateTime(2026, 11, 1)), (
      total: 3,
      recalled: 2,
    ));
    expect(await review.retention(DateTime(2026, 12, 3)), (
      total: 0,
      recalled: 0,
    ));
  });
}
