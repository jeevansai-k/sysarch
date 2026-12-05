import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/app/reminders.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/analytics_repository.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  setUp(() async => db = await importedDb());
  tearDown(() => db.close());

  testWidgets('onboarding sets path, goal and consent, then opens Today', (
    tester,
  ) async {
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(
        db: db,
        location: '/onboarding',
        settings: const AppSettings(onboarded: false),
      ),
    );
    await settle(tester);
    expect(find.text('Welcome to Sysarch'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.text('Your study plan'), findsOneWidget);
    await tester.tap(find.text('Interview sprint'));
    await tester.tap(find.text('20 min'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.text('Your data stays here'), findsOneWidget);
    await tester.tap(find.text('Share anonymous usage'));
    await tester.pump();
    await tester.tap(find.text('Start learning'));
    await settle(tester);
    expect(find.text('Today'), findsWidgets);

    final s = (await tester.runAsync(() => SettingsRepository(db).load()))!;
    expect(s.onboarded, isTrue);
    expect(s.studyPath, StudyPath.interview);
    expect(s.dailyGoalMinutes, 20);
    expect(s.analyticsOn, isTrue);
    final queued = await tester.runAsync(
      () => AnalyticsRepository(db).pending(),
    );
    expect(queued!.single.name, 'onboarding_completed');
    await unmount(tester);
  });

  testWidgets('turning off usage sharing clears the queue', (tester) async {
    await tester.runAsync(
      () =>
          AnalyticsRepository(db)
              .track('quiz_completed', {'score': 90}, consent: true),
    );
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(
        db: db,
        location: '/settings',
        settings: const AppSettings(analyticsOn: true),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Share anonymous usage'), 200);
    await tester.tap(find.text('Share anonymous usage'));
    await settle(tester);
    final queued = await tester.runAsync(
      () => AnalyticsRepository(db).pending(),
    );
    expect(queued, isEmpty);
    await unmount(tester);
  });

  testWidgets('Android shows notification status; blocked asks again', (
    tester,
  ) async {
    final reminders = NoopReminderScheduler()..status = false;
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(db: db, location: '/settings', reminders: reminders),
    );
    await settle(tester);
    expect(find.text('Not allowed. Tap to ask again.'), findsOneWidget);
    reminders.status = true;
    await tester.tap(find.text('Not allowed. Tap to ask again.'));
    await settle(tester);
    expect(find.text('Allowed'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the first finished review session offers a reminder', (
    tester,
  ) async {
    final reminders = NoopReminderScheduler();
    await tester.runAsync(
      () =>
          ProgressRepository(db)
              .markRead('how-to-study-system-design.overview', manual: true),
    );
    setSurface(tester, desktop: false);
    await tester.pumpWidget(
      buildTestApp(db: db, location: '/review/session', reminders: reminders),
    );
    await settle(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Show answer'));
      await settle(tester, rounds: 2);
      await tester.tap(find.bySemanticsLabel(RegExp('^Good, next review')));
      await settle(tester, rounds: 2);
    }
    await settle(tester);
    expect(find.textContaining('Want a reminder'), findsOneWidget);
    await tester.tap(find.text('Remind me'));
    await settle(tester);
    final s = (await tester.runAsync(() => SettingsRepository(db).load()))!;
    expect(s.reminderAsked, isTrue);
    expect(s.remindersOn, isTrue);
    expect(reminders.scheduled, isNotNull);
    await unmount(tester);
  });
}
