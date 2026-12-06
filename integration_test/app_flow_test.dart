// End-to-end check of the real app on a desktop/device target:
//   flutter test integration_test/app_flow_test.dart -d linux
// Uses a real SQLite file (temp folder) and the real first-launch import.
//
// Needs a window that the desktop actually shows: windows launched from a
// non-interactive shell on some Wayland sessions get no frames after the
// first one. CI runs it under Xvfb (build.yml).

import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sysarch/app.dart';
import 'package:sysarch/app/providers.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';

Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  var n = 0;
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
    if (n++ % 10 == 0) {
      step('waiting for $finder');
    }
  }
  throw TestFailure('Timed out waiting for $finder');
}

Future<void> pumpFor(WidgetTester tester, Duration d) async {
  final end = DateTime.now().add(d);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void step(String s) {
  // ignore: avoid_print
  print('STEP: $s');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch → onboarding → read a lesson → settings', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('sysarch_it_');
    addTearDown(() => dir.delete(recursive: true));
    final db = AppDatabase(
      driftDatabase(
        name: 'it',
        native: DriftNativeOptions(databaseDirectory: () async => dir),
      ),
    );
    addTearDown(db.close);

    step('open db');
    final sw = Stopwatch()..start();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          // A fresh install, as main() loads it from an empty settings table.
          initialSettingsProvider.overrideWithValue(
            const AppSettings(onboarded: false),
          ),
        ],
        child: const SysarchApp(),
      ),
    );
    step('onboarding');
    await waitFor(
      tester,
      find.text('Welcome to Sysarch'),
      timeout: const Duration(seconds: 90),
    );
    // ignore: avoid_print
    print('First launch (import + first screen): ${sw.elapsedMilliseconds} ms');
    await tester.tap(find.text('Continue'));
    await waitFor(tester, find.text('Your study plan'));
    await tester.tap(find.text('Continue'));
    await waitFor(tester, find.text('Your data stays here'));
    await tester.tap(find.text('Start learning'));

    step('today');
    await waitFor(tester, find.text('NEXT LESSON'));
    // On a phone the progress card is below the fold: scroll to it.
    await tester.scrollUntilVisible(
      find.textContaining('of 337 lessons'),
      300,
      scrollable: find
          .ancestor(
            of: find.text('NEXT LESSON'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.scrollUntilVisible(
      find.text('NEXT LESSON'),
      -300,
      scrollable: find
          .ancestor(
            of: find.textContaining('of 337 lessons'),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    step('reader');
    // Centre the card first: on a phone its top edge sits under the
    // translucent top bar right after scrolling back up.
    final lesson = find.textContaining('How to study system design').first;
    await Scrollable.ensureVisible(tester.element(lesson), alignment: 0.5);
    await pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(lesson.hitTestable());
    await waitFor(tester, find.textContaining('sections read'));
    final markRead = find.text('Mark as read').first;
    await Scrollable.ensureVisible(tester.element(markRead), alignment: 0.5);
    await pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(markRead);
    await waitFor(tester, find.text('Read'));

    step('settings');
    final sidebarSettings = find.text('Settings').hitTestable();
    if (sidebarSettings.evaluate().isNotEmpty) {
      await tester.tap(sidebarSettings.first); // desktop sidebar / tablet rail
    } else {
      // Phone: Settings is the gear on Today.
      await tester.tap(find.text('Today').hitTestable().last);
      await pumpFor(tester, const Duration(milliseconds: 600));
      await tester.tap(find.bySemanticsLabel('Settings').hitTestable().first);
    }
    await waitFor(tester, find.text('REMINDERS'));
    final dark = find.text('Dark');
    await Scrollable.ensureVisible(tester.element(dark), alignment: 0.5);
    await pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(dark);
    await pumpFor(tester, const Duration(milliseconds: 600));

    final read = await db.select(db.sectionReads).get();
    expect(read, isNotEmpty);
    final settings = await SettingsRepository(db).load();
    expect(settings.onboarded, isTrue);
    expect(settings.appearance, AppearanceMode.dark);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFor(tester, const Duration(milliseconds: 300));
  });
}
