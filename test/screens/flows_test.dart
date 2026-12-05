import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:sysarch/data/db/app_database.dart';
import 'package:sysarch/data/repositories/progress_repository.dart';
import 'package:sysarch/data/repositories/settings_repository.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

/// Flows over the course's stable Part 0 (module 0.1).
const lesson1 = 'how-to-study-system-design';
const lesson1Title =
    '0.1.1  How to study system design (retrieval, spacing, notes, recall mode)';
const module01 = 'how-to-use-this-course';
const module01Title = '0.1  How to use this course';

void main() {
  late AppDatabase db;
  setUp(() async => db = await importedDb());
  tearDown(() => db.close());

  Future<void> start(
    WidgetTester tester,
    String location, {
    bool desktop = false,
    Size? size,
  }) async {
    setSurface(tester, desktop: desktop, size: size);
    await tester.pumpWidget(buildTestApp(db: db, location: location));
    await settle(tester);
  }

  /// Scrolls [f] to the middle of the screen (clear of the glass bars).
  Future<void> centre(WidgetTester tester, Finder f) async {
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(f.first), alignment: 0.5),
    );
    await settle(tester, rounds: 2);
  }

  Future<Set<String>> readSections(WidgetTester tester) async =>
      (await tester.runAsync(() => ProgressRepository(db).readSections()))!;

  testWidgets('Course → module → lesson → mark a section read', (tester) async {
    await start(tester, '/learn');
    expect(find.text('Course'), findsWidgets);
    await tester.tap(find.text(module01Title));
    await settle(tester);
    expect(find.text('LESSONS'), findsOneWidget);
    expect(find.text('Module quiz'), findsOneWidget);
    await tester.tap(find.text(lesson1Title));
    await settle(tester);
    expect(
      find.textContaining(RegExp(r'0 of \d+ sections read')),
      findsOneWidget,
    );
    await tester.tap(find.text('Mark as read').first);
    await settle(tester);
    expect(
      find.textContaining(RegExp(r'1 of \d+ sections read')),
      findsOneWidget,
    );
    expect(await readSections(tester), {'$lesson1.overview'});
    await unmount(tester);
  });

  testWidgets('a section is marked read automatically after reading time', (
    tester,
  ) async {
    await start(tester, '/learn/topic/$lesson1');
    expect(await readSections(tester), isEmpty);
    // The overview (89 words) needs ~8 s; its end is on screen.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    expect(await readSections(tester), contains('$lesson1.overview'));
    await unmount(tester);
  });

  testWidgets('Check yourself gives instant feedback', (tester) async {
    await start(tester, '/learn/topic/$lesson1');
    final option = find.bySemanticsLabel(
      RegExp('^Option B: Try to explain the main idea'),
    );
    await tester.scrollUntilVisible(
      option,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await centre(tester, option);
    await tester.tap(option);
    await settle(tester);
    expect(find.text('Correct.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Contents panel lists sections and jumps to one', (tester) async {
    await start(tester, '/learn/topic/$lesson1');
    await tester.tap(find.bySemanticsLabel('Contents'));
    await settle(tester);
    expect(find.text('Spacing beats cramming'), findsWidgets);
    await tester.tap(find.text('How progress is counted').last);
    await settle(tester, rounds: 10);
    expect(find.text('How progress is counted'), findsWidgets);
    expect(find.text('Contents'), findsNothing); // panel closed
    await unmount(tester);
  });

  testWidgets('module quiz: answer every question, see the result', (
    tester,
  ) async {
    await start(tester, '/learn/module/$module01/quiz');
    var guard = 0;
    while (find.text('Try again').evaluate().isEmpty && guard++ < 20) {
      await tester.tap(find.bySemanticsLabel(RegExp('^Option A:')).first);
      await settle(tester, rounds: 2);
      final next = find.text('Next question').evaluate().isNotEmpty
          ? find.text('Next question')
          : find.text('See results');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await settle(tester, rounds: 3);
    }
    expect(find.text('Try again'), findsOneWidget);
    expect(find.textContaining('correct ·'), findsOneWidget);
    final attempts = await tester.runAsync(
      () => db.select(db.quizAttempts).get(),
    );
    expect(attempts!.single.topicId, module01);
    await unmount(tester);
  });

  testWidgets('Book coverage lists the four books', (tester) async {
    await start(tester, '/learn/coverage');
    expect(find.textContaining('DESIGNING DATA-INTENSIVE'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('SOFTWARE ENGINEERING AT GOOGLE'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.textContaining('SOFTWARE ENGINEERING AT GOOGLE'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('review: started lessons add cards; rating saves state', (
    tester,
  ) async {
    await tester.runAsync(
      () => ProgressRepository(db).markRead('$lesson1.overview', manual: true),
    );
    await start(tester, '/review');
    expect(find.textContaining('Review 4 cards'), findsOneWidget);
    await tester.tap(find.textContaining('Review 4 cards'));
    await settle(tester);
    await tester.tap(find.text('Show answer'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('^Good, next review')));
    await settle(tester);
    expect(find.text('2 of 4'), findsOneWidget);
    final states = await tester.runAsync(() => db.select(db.cardStates).get());
    expect(states!.single.state, 'review');
    await unmount(tester);
  });

  testWidgets('Settings: Dark appearance and Reduce transparency persist', (
    tester,
  ) async {
    await start(tester, '/settings');
    await tester.scrollUntilVisible(find.text('Dark'), 200);
    await tester.tap(find.text('Dark'));
    await settle(tester);
    expect(
      Theme.of(tester.element(find.text('Settings').first)).brightness,
      Brightness.dark,
    );
    await tester.scrollUntilVisible(find.text('Reduce transparency'), 200);
    await centre(tester, find.text('Reduce transparency'));
    await tester.tap(find.text('Reduce transparency'));
    await settle(tester);
    final s = (await tester.runAsync(() => SettingsRepository(db).load()))!;
    expect(s.appearance, AppearanceMode.dark);
    expect(s.reduceTransparency, isTrue);
    await unmount(tester);
  });

  testWidgets('desktop split view: module then lesson, no back button', (
    tester,
  ) async {
    await start(tester, '/learn', desktop: true);
    expect(find.text('Choose a module'), findsOneWidget);
    await tester.tap(find.text(module01Title));
    await settle(tester);
    expect(find.text('Choose a module'), findsNothing);
    expect(find.text('LESSONS'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsNothing);
    await tester.tap(find.text(lesson1Title));
    await settle(tester);
    expect(
      find.textContaining(RegExp(r'of \d+ sections read')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Back'), findsNothing);
    expect(find.text('Course'), findsWidgets); // outline still visible
    await unmount(tester);
  });

  testWidgets('unknown lesson shows a friendly empty state', (tester) async {
    await start(tester, '/learn/topic/does-not-exist');
    expect(find.text('Lesson not found'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Today continues where you left off', (tester) async {
    await tester.runAsync(
      () =>
          ProgressRepository(db)
              .recordVisit(lesson1, '$lesson1.spacing-beats-cramming'),
    );
    await start(tester, '/today');
    expect(find.text('CONTINUE LESSON'), findsOneWidget);
    expect(find.text('Spacing beats cramming'), findsOneWidget);
    await tester.tap(find.text('Spacing beats cramming'));
    await settle(tester, rounds: 10);
    expect(find.text('Spacing beats cramming'), findsWidgets);
    expect(find.text('Mark as read'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('fresh install: Today suggests lesson 0.1.1, then the next', (
    tester,
  ) async {
    await start(tester, '/today');
    expect(find.text('NEXT LESSON'), findsOneWidget);
    expect(find.text(lesson1Title), findsOneWidget);
    expect(find.textContaining('min today'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('What a system designer actually does'),
      200,
    );
    expect(find.text('What a system designer actually does'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('desktop: Contents slides in from the right and back out', (
    tester,
  ) async {
    await start(tester, '/learn/topic/$lesson1', desktop: true);
    await tester.tap(find.bySemanticsLabel('Contents'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120)); // mid-animation
    final title = find.text('Contents');
    final midX = tester.getTopLeft(title).dx;
    await tester.pumpAndSettle();
    final restX = tester.getTopLeft(title).dx;
    expect(midX, greaterThan(restX)); // arriving from the right edge
    expect(restX, greaterThan(1280 - 400)); // docked on the trailing side

    await tester.tap(find.bySemanticsLabel('Close Contents').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(title).dx, greaterThan(restX));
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
      '/learn/module/$module01',
      '/review',
      '/settings',
      '/search',
      '/saved',
      '/insights',
      '/onboarding',
      '/learn/topic/$lesson1',
    ]) {
      testWidgets(
        'meets tap-target, label and contrast guidelines on $location',
        (tester) async {
          final handle = tester.ensureSemantics();
          // Tall phone: content behind the floating glass tab bar is
          // blurred on purpose and would be sampled as low contrast.
          await start(tester, location, size: const Size(390, 1600));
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
