import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/services/reminder_planner.dart';

void main() {
  const seven = 19 * 60;

  PlannedReminder plan(
    DateTime now, {
    List<DateTime> due = const [],
    bool studied = false,
    int at = seven,
  }) => ReminderPlanner.plan(
    now: now,
    reminderMinutes: at,
    dueTimes: due,
    studiedToday: studied,
  );

  test('cards due by tonight give a review reminder tonight', () {
    final now = DateTime(2026, 11, 27, 10);
    final r = plan(
      now,
      due: [DateTime(2026, 11, 27, 8), DateTime(2026, 11, 27, 18)],
    );
    expect(r.at, DateTime(2026, 11, 27, 19));
    expect(r.kind, ReminderKind.review);
    expect(r.dueCards, 2);
    expect(r.body, '2 cards due, about 1 minute');
    expect(r.route, '/review');
  });

  test('cards due after the reminder time are not counted tonight', () {
    final r = plan(
      DateTime(2026, 11, 27, 10),
      due: [DateTime(2026, 11, 27, 21)],
    );
    expect(r.kind, ReminderKind.study);
    expect(r.at, DateTime(2026, 11, 27, 19));
  });

  test('after the reminder time, the next one is tomorrow', () {
    final r = plan(
      DateTime(2026, 11, 27, 20),
      due: [DateTime(2026, 11, 28, 9)],
    );
    expect(r.at, DateTime(2026, 11, 28, 19));
    expect(r.kind, ReminderKind.review);
    expect(r.dueCards, 1);
  });

  test('nothing due and already studied today skips to tomorrow', () {
    final r = plan(DateTime(2026, 11, 27, 10), studied: true);
    expect(r.at, DateTime(2026, 11, 28, 19));
    expect(r.kind, ReminderKind.study);
    expect(r.route, '/today');
  });

  test('cards due still remind tonight even after studying', () {
    final r = plan(
      DateTime(2026, 11, 27, 10),
      studied: true,
      due: [DateTime(2026, 11, 27, 9)],
    );
    expect(r.at, DateTime(2026, 11, 27, 19));
    expect(r.kind, ReminderKind.review);
  });

  test('an early-morning time uses the 04:00 study day', () {
    // 02:00 tomorrow is still today's study day, so after studying today
    // the reminder moves to 02:00 the day after.
    final r = plan(DateTime(2026, 11, 27, 22), studied: true, at: 2 * 60);
    expect(r.at, DateTime(2026, 11, 29, 2));
    final fresh = plan(DateTime(2026, 11, 27, 22), at: 2 * 60);
    expect(fresh.at, DateTime(2026, 11, 28, 2));
  });

  test('wall-clock time holds across DST changes', () {
    for (final day in [
      DateTime(2026, 3, 7, 20), // US spring forward on 8 Mar
      DateTime(2026, 3, 28, 20), // EU spring forward on 29 Mar
      DateTime(2026, 10, 24, 20), // EU fall back on 25 Oct
      DateTime(2026, 10, 31, 20), // US fall back on 1 Nov
    ]) {
      final r = plan(day);
      expect(r.at.hour, 19, reason: '$day');
      expect(r.at.minute, 0);
      expect(r.at.day, DateTime(day.year, day.month, day.day + 1).day);
    }
  });

  test('out-of-range times are clamped', () {
    final r = plan(DateTime(2026, 11, 27, 10), at: 99999);
    expect(r.at, DateTime(2026, 11, 27, 23, 59));
  });

  test('singular wording', () {
    final r = plan(DateTime(2026, 11, 27, 10), due: [DateTime(2026, 11, 27)]);
    expect(r.body, '1 card due, about 1 minute');
  });

  group('planAhead', () {
    test('one reminder a day for a week, starting with plan()', () {
      final now = DateTime(2026, 11, 27, 10);
      final due = [DateTime(2026, 11, 27, 8), DateTime(2026, 11, 29, 9)];
      final week = ReminderPlanner.planAhead(
        now: now,
        reminderMinutes: seven,
        dueTimes: due,
        studiedToday: false,
      );
      expect(week, hasLength(7));
      expect(week.first, plan(now, due: due));
      expect([for (final r in week) r.at.day], [27, 28, 29, 30, 1, 2, 3]);
      expect(week.every((r) => r.at.hour == 19 && r.at.minute == 0), isTrue);
      // Cards accumulate: 1 due by the 27th and 28th, 2 from the 29th.
      expect([for (final r in week) r.dueCards], [1, 1, 2, 2, 2, 2, 2]);
      expect(week.every((r) => r.kind == ReminderKind.review), isTrue);
    });

    test('days with nothing due get a study reminder', () {
      final week = ReminderPlanner.planAhead(
        now: DateTime(2026, 11, 27, 10),
        reminderMinutes: seven,
        dueTimes: const [],
        studiedToday: true,
        days: 3,
      );
      expect([for (final r in week) r.at.day], [28, 29, 30]);
      expect(week.every((r) => r.kind == ReminderKind.study), isTrue);
    });

    test('holds the wall-clock time across DST', () {
      final week = ReminderPlanner.planAhead(
        now: DateTime(2026, 3, 25, 20),
        reminderMinutes: 9 * 60 + 30,
        dueTimes: const [],
        studiedToday: false,
      );
      expect(week.every((r) => r.at.hour == 9 && r.at.minute == 30), isTrue);
    });
  });
}
