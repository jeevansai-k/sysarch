import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';
import 'package:sysarch/domain/services/reading_rule.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  setUp(() async => db = await importedDb());
  tearDown(() => db.close());

  Future<void> start(
    WidgetTester tester,
    String location, {
    bool desktop = false,
  }) async {
    setSurface(tester, desktop: desktop);
    await tester.pumpWidget(buildTestApp(db: db, location: location));
    await settle(tester);
  }

  testWidgets(
    'Learn → open a lesson → mark a section read → progress updates',
    (tester) async {
      await start(tester, '/learn');
      expect(find.text('Learn'), findsWidgets);
      await tester.tap(find.text('Latency vs throughput'));
      await settle(tester);
      expect(find.textContaining('0 of 1 section read'), findsOneWidget);
      await tester.tap(find.text('Mark as read').first);
      await settle(tester);
      expect(find.textContaining('1 of 1 section read'), findsOneWidget);
      expect(await ProgressRepository(db).readSections(), {
        'latency-vs-throughput.overview',
      });
      // Back to the list: the topic now shows as done.
      await tester.tap(find.bySemanticsLabel('Back'));
      await settle(tester);
      expect(find.text('Done'), findsOneWidget);
      // Tap again to undo.
      await tester.tap(find.text('Latency vs throughput'));
      await settle(tester);
      await tester.tap(find.text('Read').first);
      await settle(tester);
      expect(await ProgressRepository(db).readSections(), isEmpty);
      await unmount(tester);
    },
  );

  testWidgets('a section is marked read automatically after reading time', (
    tester,
  ) async {
    await start(tester, '/learn/topic/latency-vs-throughput');
    expect(await ProgressRepository(db).readSections(), isEmpty);
    // 40 words → 3.6 s required; the end is on screen.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    expect(await ProgressRepository(db).readSections(), {
      'latency-vs-throughput.overview',
    });
    await unmount(tester);
  });

  testWidgets('only sections short enough for the time spent get marked read', (
    tester,
  ) async {
    await start(tester, '/learn/topic/database');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    final read = await ProgressRepository(db).readSections();
    final words = {
      for (final s in await db.select(db.sections).get()) s.id: s.words,
    };
    for (final id in read) {
      expect(
        ReadingRule.requiredSeconds(words[id]!),
        lessThanOrEqualTo(8),
        reason: id,
      );
    }
    expect(
      read.contains('database.relational-database-management-system-rdbms'),
      isFalse,
    );
    await unmount(tester);
  });

  testWidgets('Contents panel lists sections and jumps to one', (tester) async {
    await start(tester, '/learn/topic/cache');
    await tester.tap(find.bySemanticsLabel('Contents'));
    await settle(tester);
    expect(find.text('Write-through'), findsWidgets);
    await tester.tap(find.text('Application caching').last);
    await settle(tester, rounds: 10);
    expect(find.text('Application caching'), findsWidgets);
    expect(find.text('Contents'), findsNothing); // panel closed
    await unmount(tester);
  });

  testWidgets('Settings: Dark appearance and Reduce transparency persist', (
    tester,
  ) async {
    await start(tester, '/settings');
    await tester.tap(find.text('Dark'));
    await settle(tester);
    expect(
      Theme.of(tester.element(find.text('Settings').first)).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Reduce transparency'));
    await settle(tester);
    final s = await SettingsRepository(db).load();
    expect(s.appearance, AppearanceMode.dark);
    expect(s.reduceTransparency, isTrue);
    await unmount(tester);
  });

  testWidgets(
    'desktop split view swaps lessons in place without a back button',
    (tester) async {
      await start(tester, '/learn', desktop: true);
      expect(find.text('Choose a topic'), findsOneWidget);
      await tester.tap(find.text('Consistency patterns'));
      await settle(tester);
      expect(find.text('Choose a topic'), findsNothing);
      expect(find.bySemanticsLabel('Back'), findsNothing);
      expect(find.text('Learn'), findsWidgets); // list still visible
      await unmount(tester);
    },
  );

  testWidgets('unknown lesson shows a friendly empty state', (tester) async {
    await start(tester, '/learn/topic/does-not-exist');
    expect(find.text('Lesson not found'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Today continues where you left off', (tester) async {
    await ProgressRepository(db).recordVisit('cache', 'cache.write-through');
    await start(tester, '/today');
    expect(find.text('Continue reading'.toUpperCase()), findsOneWidget);
    expect(find.text('Write-through'), findsOneWidget);
    await tester.tap(find.text('Cache'));
    await settle(tester);
    expect(find.text('Cache'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('fresh install: Today does not suggest the same topic twice', (
    tester,
  ) async {
    await start(tester, '/today');
    expect(find.text('START LEARNING'), findsOneWidget);
    expect(find.text('Performance vs scalability'), findsOneWidget);
    expect(find.text('Latency vs throughput'), findsOneWidget); // up next
    await unmount(tester);
  });

  testWidgets('desktop split view keeps the list scroll position', (
    tester,
  ) async {
    await start(tester, '/learn', desktop: true);
    final list = find.byType(Scrollable).first;
    await tester.drag(list, const Offset(0, -500));
    await settle(tester);
    final before = tester.state<ScrollableState>(list).position.pixels;
    expect(before, greaterThan(200));
    await tester.tap(find.text('Load balancer'));
    await settle(tester);
    final after = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    expect(after, closeTo(before, 1));
    await unmount(tester);
  });

  testWidgets('section counts match between Learn and the reader', (
    tester,
  ) async {
    await start(tester, '/learn');
    expect(
      find.textContaining('1 section · 1 min'),
      findsWidgets,
    ); // Latency vs throughput
    await tester.tap(find.text('Latency vs throughput'));
    await settle(tester);
    expect(find.textContaining('0 of 1 section read'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('desktop: Contents slides in from the right and back out', (
    tester,
  ) async {
    await start(tester, '/learn/topic/cache', desktop: true);
    await tester.tap(find.bySemanticsLabel('Contents'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120)); // mid-animation
    final title = find.text('Contents');
    final midX = tester.getTopLeft(title).dx;
    await tester.pumpAndSettle();
    final restX = tester.getTopLeft(title).dx;
    expect(midX, greaterThan(restX)); // arriving from the right edge
    expect(restX, greaterThan(1280 - 400)); // docked on the trailing side
    expect(
      tester.getSize(find.byType(SafeArea).last).height,
      greaterThan(700),
    ); // full height

    await tester.tap(find.bySemanticsLabel('Close Contents').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      tester.getTopLeft(title).dx,
      greaterThan(restX),
    ); // leaving to the right
    await tester.pumpAndSettle();
    expect(find.text('Contents'), findsNothing);

    // Escape closes it too.
    await tester.tap(find.bySemanticsLabel('Contents'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Contents'), findsNothing);
    await unmount(tester);
  });

  group('accessibility guidelines', () {
    for (final location in [
      '/today',
      '/learn',
      '/settings',
      '/learn/topic/load-balancer',
    ]) {
      testWidgets(
        'meets tap-target, label and contrast guidelines on $location',
        (tester) async {
          final handle = tester.ensureSemantics();
          await start(tester, location);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
          await unmount(tester);
        },
      );
    }
  });
}
