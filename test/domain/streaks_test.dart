import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/services/streaks.dart';

void main() {
  // Friday 27 Nov 2026, 10:00 → study day 2026-11-27.
  final now = DateTime(2026, 11, 27, 10);

  test('no activity means no streak', () {
    final s = StreakCalculator.compute(const [], now);
    expect(s.current, 0);
    expect(s.best, 0);
    expect(s.activeToday, isFalse);
    expect(s.week.length, 7);
    expect(s.week.last.isToday, isTrue);
    expect(s.week.every((d) => !d.active), isTrue);
  });

  test('counts consecutive days ending today', () {
    final s = StreakCalculator.compute([
      '2026-11-25',
      '2026-11-26',
      '2026-11-27',
    ], now);
    expect(s.current, 3);
    expect(s.activeToday, isTrue);
  });

  test('a streak ending yesterday is still alive today', () {
    final s = StreakCalculator.compute(['2026-11-25', '2026-11-26'], now);
    expect(s.current, 2);
    expect(s.activeToday, isFalse);
  });

  test('a gap of a full day breaks the streak', () {
    final s = StreakCalculator.compute(['2026-11-24', '2026-11-25'], now);
    expect(s.current, 0);
    expect(s.best, 2);
  });

  test('best streak is the longest run', () {
    final s = StreakCalculator.compute([
      '2026-11-01',
      '2026-11-02',
      '2026-11-03',
      '2026-11-04',
      '2026-11-26',
      '2026-11-27',
    ], now);
    expect(s.current, 2);
    expect(s.best, 4);
  });

  test('runs across month and year ends', () {
    final s = StreakCalculator.compute([
      '2026-12-30',
      '2026-12-31',
      '2027-01-01',
    ], DateTime(2027, 1, 1, 9));
    expect(s.current, 3);
  });

  test('study days roll over at 04:00', () {
    // 02:00 on the 28th still belongs to the 27th.
    final late = DateTime(2026, 11, 28, 2);
    final s = StreakCalculator.compute(['2026-11-27'], late);
    expect(s.activeToday, isTrue);
    expect(s.current, 1);
    final morning = DateTime(2026, 11, 28, 5);
    final m = StreakCalculator.compute(['2026-11-27'], morning);
    expect(m.activeToday, isFalse);
    expect(m.current, 1);
  });

  test('DST changes do not split or merge days', () {
    // Around the EU (29 Mar) and US (8 Mar) spring-forward dates.
    final s = StreakCalculator.compute([
      '2026-03-07',
      '2026-03-08',
      '2026-03-09',
      '2026-03-28',
      '2026-03-29',
      '2026-03-30',
    ], DateTime(2026, 3, 30, 12));
    expect(s.current, 3);
    expect(s.best, 3);
  });

  test('week strip is the last seven days, oldest first', () {
    final s = StreakCalculator.compute(['2026-11-21', '2026-11-27'], now);
    expect(s.week.first.day, DateTime(2026, 11, 21));
    expect(s.week.first.active, isTrue);
    expect(s.week.last.day, DateTime(2026, 11, 27));
    expect([for (final d in s.week) d.active].where((a) => a).length, 2);
  });

  test('bad keys are ignored', () {
    final s = StreakCalculator.compute(['nope', '2026-11-27'], now);
    expect(s.current, 1);
  });

  test('isActive needs a meaningful action', () {
    expect(StreakCalculator.isActive(), isFalse);
    expect(StreakCalculator.isActive(reviews: 1), isTrue);
    expect(StreakCalculator.isActive(sectionsRead: 1), isTrue);
    expect(StreakCalculator.isActive(quizAnswers: 1), isTrue);
    expect(StreakCalculator.isActive(exercisesCompleted: 1), isTrue);
  });
}
