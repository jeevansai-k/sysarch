import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/app/reminders.dart';
import 'package:sysarch/domain/services/reminder_planner.dart';

void main() {
  PlannedReminder at(int day, int hour) => PlannedReminder(
    at: DateTime(2026, 12, day, hour),
    kind: ReminderKind.study,
    dueCards: 0,
  );
  final week = [at(6, 19), at(7, 19), at(8, 19)];

  test('nothing before the first reminder', () {
    expect(
      LocalReminderScheduler.takeDue(week, DateTime(2026, 12, 6, 18, 59)),
      isNull,
    );
  });

  test('shows the reminder once its time comes', () {
    expect(
      LocalReminderScheduler.takeDue(week, DateTime(2026, 12, 6, 19, 0, 20)),
      week.first,
    );
  });

  test('after waking from sleep, shows only the latest missed one', () {
    expect(
      LocalReminderScheduler.takeDue(week, DateTime(2026, 12, 7, 19, 30)),
      week[1],
    );
  });

  test('skips a reminder missed by more than two hours', () {
    expect(
      LocalReminderScheduler.takeDue(week, DateTime(2026, 12, 6, 21, 30)),
      isNull,
    );
  });
}
