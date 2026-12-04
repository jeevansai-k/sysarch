import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/core/clock.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/review_repository.dart';
import 'package:sysarch/domain/services/sm2.dart';

import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late ReviewRepository repo;
  final clock = FixedClock(DateTime(2026, 12, 2, 10));
  setUp(() async {
    db = await importedDb();
    repo = ReviewRepository(db, clock: clock);
  });
  tearDown(() => db.close());

  Future<void> startLesson() => ProgressRepository(
    db,
    clock: clock,
  ).markRead('how-to-study-system-design.overview', manual: true);

  test('no cards until a lesson is started', () async {
    expect(await repo.session(newPerDay: 15), isEmpty);
    expect((await repo.summary(newPerDay: 15)).total, 0);
  });

  test(
    'starting a lesson introduces its cards, up to the daily limit',
    () async {
      await startLesson();
      final all = await repo.session(newPerDay: 15);
      expect(all, hasLength(4));
      expect(all.every((c) => c.isNew), isTrue);
      expect(all.first.lessonId, 'how-to-study-system-design');
      expect(await repo.session(newPerDay: 2), hasLength(2));
    },
  );

  test('rating schedules the card and counts it; undo restores', () async {
    await startLesson();
    final card = (await repo.session(newPerDay: 15)).first;
    final log = await repo.rate(card, Rating.good);
    final state = await (db.select(
      db.cardStates,
    )..where((s) => s.cardId.equals(card.id))).getSingle();
    expect(state.state, 'review');
    expect(state.dueAt, DateTime(2026, 12, 3, 4));
    final s = await repo.summary(newPerDay: 15);
    expect(s.reviewedToday, 1);
    expect(s.newAvailable, 3);
    expect(s.forecast.first, 1); // due tomorrow

    await repo.undo(log);
    expect(await db.select(db.cardStates).get(), isEmpty);
    final after = await repo.summary(newPerDay: 15);
    expect(after.reviewedToday, 0);
    expect(after.newAvailable, 4);
  });

  test('cards come back when due', () async {
    await startLesson();
    final card = (await repo.session(newPerDay: 15)).first;
    await repo.rate(card, Rating.good);
    clock.value = DateTime(2026, 12, 3, 9);
    final due = await repo.session(newPerDay: 0);
    expect(due.single.id, card.id);
    expect(due.single.schedule.phase, CardPhase.review);
  });
}
