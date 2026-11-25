// Spike A: frame timings while scrolling under glass bars vs solid bars.
//   flutter drive --profile -d linux \
//     --driver=test_driver/perf_driver.dart \
//     --target=integration_test/blur_perf_test.dart
// On Android use a physical device id (never a local emulator, ADR-005).

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sysarch/spikes/blur_spike.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> scrollAround(WidgetTester tester) async {
    final list = find.byKey(const ValueKey('blur-spike-list'));
    for (var i = 0; i < 6; i++) {
      await tester.fling(list, const Offset(0, -600), 3000);
      await tester.pumpAndSettle();
    }
    for (var i = 0; i < 3; i++) {
      await tester.fling(list, const Offset(0, 600), 3000);
      await tester.pumpAndSettle();
    }
  }

  for (final blur in [true, false]) {
    testWidgets('scroll with blur=$blur', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: BlurSpikePage(blur: blur),
        ),
      );
      await tester.pumpAndSettle();
      await binding.watchPerformance(
        () => scrollAround(tester),
        reportKey: blur ? 'blur_on' : 'blur_off',
      );
    });
  }
}
