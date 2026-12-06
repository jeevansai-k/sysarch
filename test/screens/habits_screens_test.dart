import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/app/reminders.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';
import 'package:sysarch/domain/services/reminder_planner.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  setUp(() async => db = await importedDb());
  tearDown(() => db.close());

  Future<void> addDay(String day, {int sections = 1, int seconds = 600}) =>
      db.customStatement(
        'INSERT INTO daily_activity(day, sections_read, study_seconds) '
        'VALUES (?, ?, ?)',
        [day, sections, seconds],
      );

  testWidgets('turning on reminders schedules one; off cancels', (
    tester,
  ) async {
    final reminders = NoopReminderScheduler();
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(db: db, location: '/settings', reminders: reminders),
    );
    await settle(tester);
    expect(find.text('Time'), findsNothing);
    await tester.tap(find.text('Daily reminder'));
    await settle(tester);
    expect(find.text('Time'), findsOneWidget);
    final planned = reminders.scheduled;
    expect(planned, isNotNull);
    // Fixed now is 10:00; nothing studied or due → a study nudge at 19:00.
    expect(planned!.at, DateTime(2026, 11, 27, 19));
    expect(planned.kind, ReminderKind.study);
    // A week is scheduled so reminders continue if the app is not opened.
    expect(reminders.all, hasLength(7));
    expect(reminders.all.last.at, DateTime(2026, 12, 3, 19));

    await tester.tap(find.text('Daily reminder'));
    await settle(tester);
    expect(reminders.scheduled, isNull);
    expect(find.text('Time'), findsNothing);
    await unmount(tester);
  });

  testWidgets('denied permission keeps reminders off', (tester) async {
    final reminders = NoopReminderScheduler()..permission = false;
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(db: db, location: '/settings', reminders: reminders),
    );
    await settle(tester);
    await tester.tap(find.text('Daily reminder'));
    await settle(tester);
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    expect(find.text('Time'), findsNothing);
    expect(reminders.scheduled, isNull);
    await unmount(tester);
  });

  testWidgets('studying today moves the reminder to tomorrow', (tester) async {
    final reminders = NoopReminderScheduler();
    await addDay('2026-11-27');
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(
        db: db,
        location: '/settings',
        reminders: reminders,
        settings: const AppSettings(remindersOn: true, reminderMinutes: 1200),
      ),
    );
    await settle(tester);
    expect(reminders.scheduled?.at, DateTime(2026, 11, 28, 20));
    expect(find.text('Time'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Today shows the streak and opens Insights', (tester) async {
    for (final d in ['2026-11-25', '2026-11-26', '2026-11-27']) {
      await addDay(d);
    }
    setSurface(tester, desktop: false);
    await tester.pumpWidget(buildTestApp(db: db));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('3 days in a row'), 200);
    expect(find.text('3 days in a row'), findsOneWidget);
    await tester.tap(find.text('3 days in a row'));
    await settle(tester);
    expect(find.text('Insights'), findsWidgets);
    expect(find.text('Streak'), findsOneWidget);
    expect(find.text('30 minutes of study'), findsOneWidget);
    expect(find.text('No reviews yet'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Insights with no activity', (tester) async {
    setSurface(tester, desktop: true, size: const Size(1280, 1600));
    await tester.pumpWidget(buildTestApp(db: db, location: '/insights'));
    await settle(tester);
    expect(find.text('0 days'), findsNWidgets(2));
    expect(find.text('0 of 30'), findsOneWidget);
    expect(find.textContaining('Foundations'), findsWidgets);
    expect(find.text('PROGRESS BY PART'), findsOneWidget);
    await unmount(tester);
  });
}
