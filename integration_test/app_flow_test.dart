// End-to-end check of the real app on a desktop/device target:
//   flutter test integration_test/app_flow_test.dart -d linux
// Uses a real SQLite file (temp folder) and the real first-launch import.
//
// Needs a window that the desktop actually shows: windows launched from a
// non-interactive shell on some Wayland sessions get no frames after the
// first one. CI runs it under Xvfb (build.yml).

import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sysarch/app.dart';
import 'package:sysarch/app/providers.dart';
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/features/reader/image_viewer.dart';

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

  testWidgets('first launch → read a lesson → zoom a diagram → settings', (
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
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const SysarchApp(),
      ),
    );
    step('pumped app');
    await waitFor(
      tester,
      find.text('Today'),
      timeout: const Duration(seconds: 90),
    );
    step('today visible');
    await waitFor(tester, find.textContaining('topics complete'));
    // ignore: avoid_print
    print('First launch (import + first screen): ${sw.elapsedMilliseconds} ms');

    step('learn');
    await tester.tap(find.text('Learn').first);
    await waitFor(tester, find.text('Load balancer'));
    // Scroll the Learn list itself (other tabs' scrollables stay mounted).
    final learnList = find
        .ancestor(
          of: find.text('Study guide'),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Load balancer').hitTestable(),
      200,
      scrollable: learnList,
    );
    await tester.tap(find.text('Load balancer').hitTestable());
    await waitFor(tester, find.textContaining('sections read'));

    step('reader open');
    final markRead = find.text('Mark as read').first;
    await Scrollable.ensureVisible(tester.element(markRead), alignment: 0.5);
    await pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(markRead);
    await waitFor(tester, find.text('Read'));

    step('viewer');
    final figure = find.bySemanticsLabel(RegExp('Double tap to zoom')).first;
    await Scrollable.ensureVisible(tester.element(figure), alignment: 0.5);
    await pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(figure);
    await waitFor(tester, find.byType(ImageViewer));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await pumpFor(tester, const Duration(milliseconds: 700));
    expect(find.byType(ImageViewer), findsNothing);

    step('contents');
    await tester.tap(find.bySemanticsLabel('Contents').first);
    await waitFor(tester, find.text('Contents')); // panel header
    await pumpFor(
      tester,
      const Duration(milliseconds: 600),
    ); // finish sliding in
    // Tap the row inside the panel (the lesson shows the same heading).
    await tester.tap(
      find.descendant(
        of: find.byType(ListView).last,
        matching: find.text('Layer 7 load balancing'),
      ),
    );
    await pumpFor(tester, const Duration(seconds: 1));

    expect(find.text('Contents'), findsNothing); // panel closed after the jump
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
    await waitFor(tester, find.text('Appearance'.toUpperCase()));
    await tester.tap(find.text('Dark'));
    await pumpFor(tester, const Duration(milliseconds: 600));

    final read = await db.select(db.sectionReads).get();
    expect(read.map((r) => r.sectionId), contains('load-balancer.overview'));
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFor(tester, const Duration(milliseconds: 300));
  });
}
