import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/spikes/motion_spike.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(400, 800),
    disableAnimations: reduceMotion,
  ),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: SizedBox(width: 400, height: 800, child: child)),
  ),
);

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
  });
  tearDown(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  group('SwipeCardDemo', () {
    testWidgets('fast flick right commits Good', (tester) async {
      SwipeOutcome? outcome;
      await tester.pumpWidget(
        _host(SwipeCardDemo(onCommit: (o) => outcome = o)),
      );
      await tester.fling(
        find.byKey(const ValueKey('swipe-card')),
        const Offset(120, 0),
        1500,
      );
      await tester.pumpAndSettle();
      expect(outcome, SwipeOutcome.good);
    });

    testWidgets('fast flick left commits Again', (tester) async {
      SwipeOutcome? outcome;
      await tester.pumpWidget(
        _host(SwipeCardDemo(onCommit: (o) => outcome = o)),
      );
      await tester.fling(
        find.byKey(const ValueKey('swipe-card')),
        const Offset(-120, 0),
        1500,
      );
      await tester.pumpAndSettle();
      expect(outcome, SwipeOutcome.again);
    });

    testWidgets('slow short drag springs back without committing', (
      tester,
    ) async {
      SwipeOutcome? outcome;
      await tester.pumpWidget(
        _host(SwipeCardDemo(onCommit: (o) => outcome = o)),
      );
      await tester.timedDrag(
        find.byKey(const ValueKey('swipe-card')),
        const Offset(60, 0),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(outcome, isNull);
      final state = tester.state<SwipeCardDemoState>(
        find.byType(SwipeCardDemo),
      );
      expect(state.offset, closeTo(0, 0.05));
    });

    testWidgets('screen readers get Again/Good actions', (tester) async {
      final handle = tester.ensureSemantics();
      SwipeOutcome? outcome;
      await tester.pumpWidget(
        _host(SwipeCardDemo(onCommit: (o) => outcome = o)),
      );
      final node = tester.getSemantics(
        find.byKey(const ValueKey('swipe-card')),
      );
      expect(node.getSemanticsData().customSemanticsActionIds, isNotEmpty);
      handle.dispose();
      expect(outcome, isNull);
    });

    testWidgets('reduced motion still commits (no spring)', (tester) async {
      SwipeOutcome? outcome;
      await tester.pumpWidget(
        _host(SwipeCardDemo(onCommit: (o) => outcome = o), reduceMotion: true),
      );
      await tester.fling(
        find.byKey(const ValueKey('swipe-card')),
        const Offset(120, 0),
        1500,
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(outcome, SwipeOutcome.good);
    });
  });

  group('DetentSheetDemo', () {
    testWidgets('flick up snaps to the top detent', (tester) async {
      await tester.pumpWidget(_host(const DetentSheetDemo()));
      final state = tester.state<DetentSheetDemoState>(
        find.byType(DetentSheetDemo),
      );
      expect(state.top, closeTo(400, 0.5)); // starts at 0.5 · 800
      await tester.flingFrom(
        const Offset(200, 420),
        const Offset(0, -80),
        1500,
      );
      await tester.pumpAndSettle();
      expect(state.top, closeTo(0.08 * 800, 0.5));
    });

    testWidgets('small slow drag returns to the nearest detent', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const DetentSheetDemo()));
      final state = tester.state<DetentSheetDemoState>(
        find.byType(DetentSheetDemo),
      );
      await tester.timedDragFrom(
        const Offset(200, 420),
        const Offset(0, 40),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(state.top, closeTo(400, 0.5));
    });
  });

  group('ImageDismissDemo', () {
    testWidgets('flick down dismisses', (tester) async {
      await tester.pumpWidget(_host(const ImageDismissDemo()));
      await tester.fling(
        find.byKey(const ValueKey('image')),
        const Offset(0, 120),
        1500,
      );
      await tester.pumpAndSettle();
      expect(find.text('Dismissed — tap to reset'), findsOneWidget);
    });

    testWidgets('small drag springs back', (tester) async {
      await tester.pumpWidget(_host(const ImageDismissDemo()));
      await tester.timedDrag(
        find.byKey(const ValueKey('image')),
        const Offset(10, 40),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dismissed — tap to reset'), findsNothing);
    });
  });
}
