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
    await tester.scrollUntilVisible(
      find.text('Load balancer'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Load balancer'));
    await waitFor(tester, find.textContaining('sections read'));

    step('reader open');
    await tester.tap(find.text('Mark as read').first);
    await waitFor(tester, find.text('Read'));

    step('viewer');
    await tester.tap(find.bySemanticsLabel(RegExp('Double tap to zoom')).first);
    await waitFor(tester, find.bySemanticsLabel('Close image'));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.tap(find.bySemanticsLabel('Close image'));
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.bySemanticsLabel('Close image'), findsNothing);

    step('contents');
    await tester.tap(find.bySemanticsLabel('Contents').first);
    await waitFor(tester, find.text('Layer 7 load balancing'));
    await tester.tap(find.text('Layer 7 load balancing').last);
    await pumpFor(tester, const Duration(seconds: 1));

    step('settings');
    await tester.tap(find.bySemanticsLabel('Settings').first);
    await waitFor(tester, find.text('Appearance'.toUpperCase()));
    await tester.tap(find.text('Dark'));
    await pumpFor(tester, const Duration(milliseconds: 600));

    final read = await db.select(db.sectionReads).get();
    expect(read.map((r) => r.sectionId), contains('load-balancer.overview'));
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFor(tester, const Duration(milliseconds: 300));
  });
}
