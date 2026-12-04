import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/services/sm2.dart';

void main() {
  // Wednesday 2 Dec 2026, 10:00 (study day = 2 Dec).
  final now = DateTime(2026, 12, 2, 10);
  DateTime day(int n) => DateTime(2026, 12, 2 + n, 4);

  group('new and learning cards', () {
    test('Again requeues in 10 minutes and stays learning', () {
      final s = Sm2Scheduler.rate(CardSchedule.fresh, Rating.again, now);
      expect(s.phase, CardPhase.learning);
      expect(s.dueAt, now.add(const Duration(minutes: 10)));
      expect(s.repetitions, 0);
    });

    test('Good graduates to 1 day, Easy to 4 days', () {
      final good = Sm2Scheduler.rate(CardSchedule.fresh, Rating.good, now);
      expect(good.phase, CardPhase.review);
      expect(good.intervalDays, 1);
      expect(good.dueAt, day(1));
      expect(good.repetitions, 1);
      final easy = Sm2Scheduler.rate(CardSchedule.fresh, Rating.easy, now);
      expect(easy.intervalDays, 4);
      expect(easy.dueAt, day(4));
    });
  });

  group('review cards', () {
    const second = CardSchedule(
      phase: CardPhase.review,
      intervalDays: 1,
      repetitions: 1,
    );
    const mature = CardSchedule(
      phase: CardPhase.review,
      intervalDays: 6,
      ease: 2.5,
      repetitions: 2,
    );

    test('second Good review goes to 6 days', () {
      final s = Sm2Scheduler.rate(second, Rating.good, now);
      expect(s.intervalDays, 6);
      expect(s.repetitions, 2);
    });

    test('Good multiplies by ease; Hard by 1.2 and lowers ease', () {
      expect(Sm2Scheduler.rate(mature, Rating.good, now).intervalDays, 15);
      final hard = Sm2Scheduler.rate(mature, Rating.hard, now);
      expect(hard.intervalDays, 7); // max(6 × 1.2, 6 + 1)
      expect(hard.ease, closeTo(2.35, 1e-9));
    });

    test('Easy adds a bonus and raises ease', () {
      final s = Sm2Scheduler.rate(mature, Rating.easy, now);
      expect(s.intervalDays, closeTo(19.5, 1)); // 6 × 2.5 × 1.3 ± fuzz-free
      expect(s.ease, closeTo(2.65, 1e-9));
    });

    test('Again lapses into relearning and lowers ease', () {
      final s = Sm2Scheduler.rate(mature, Rating.again, now);
      expect(s.phase, CardPhase.relearning);
      expect(s.lapses, 1);
      expect(s.repetitions, 0);
      expect(s.ease, closeTo(2.3, 1e-9));
      expect(s.dueAt, now.add(const Duration(minutes: 10)));
      // Relearned: back to review at one day.
      final back = Sm2Scheduler.rate(s, Rating.good, now);
      expect(back.phase, CardPhase.review);
      expect(back.intervalDays, 1);
    });

    test('ease never drops below 1.3', () {
      var s = const CardSchedule(
        phase: CardPhase.review,
        intervalDays: 10,
        ease: 1.35,
        repetitions: 4,
      );
      for (var i = 0; i < 5; i++) {
        s = Sm2Scheduler.rate(s, Rating.hard, now);
      }
      expect(s.ease, Sm2Scheduler.minEase);
    });

    test('intervals are capped at 365 days', () {
      const s = CardSchedule(
        phase: CardPhase.review,
        intervalDays: 300,
        ease: 2.5,
        repetitions: 8,
      );
      expect(Sm2Scheduler.rate(s, Rating.easy, now).intervalDays, 365);
    });

    test('fuzz stays within ±5% and is deterministic per card and day', () {
      final a = Sm2Scheduler.rate(mature, Rating.good, now, cardId: 'c1');
      final b = Sm2Scheduler.rate(mature, Rating.good, now, cardId: 'c1');
      expect(a, b);
      expect(a.intervalDays, inInclusiveRange(14, 16));
    });
  });

  test('due dates fall at the 04:00 study-day boundary', () {
    final late = DateTime(2026, 12, 3, 2); // still study day 2 Dec
    final s = Sm2Scheduler.rate(CardSchedule.fresh, Rating.good, late);
    expect(s.dueAt, DateTime(2026, 12, 3, 4));
  });

  test('previews show short labels', () {
    expect(Sm2Scheduler.preview(CardSchedule.fresh, Rating.again, now), '<10m');
    expect(Sm2Scheduler.preview(CardSchedule.fresh, Rating.good, now), '1d');
    expect(Sm2Scheduler.preview(CardSchedule.fresh, Rating.easy, now), '4d');
    const big = CardSchedule(
      phase: CardPhase.review,
      intervalDays: 40,
      repetitions: 5,
    );
    expect(Sm2Scheduler.preview(big, Rating.good, now), '3mo');
  });
}
