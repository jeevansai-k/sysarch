import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/app.dart';
import 'package:sysarch/app/providers.dart';
import 'package:sysarch/router.dart';

import '../support/app_harness.dart';
import '../support/test_db.dart';

void main() {
  for (final desktop in [false, true]) {
    testWidgets(
      'real first launch imports content and shows Today (desktop: $desktop)',
      (tester) async {
        setSurface(tester, desktop: desktop);
        final db = memoryDb();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              routerProvider.overrideWith((ref) {
                final r = buildRouter();
                ref.onDispose(r.dispose);
                return r;
              }),
            ],
            child: const SysarchApp(),
          ),
        );
        for (
          var i = 0;
          i < 60 && find.textContaining('modules complete').evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.textContaining('modules complete'), findsOneWidget);
        await unmount(tester);
        await tester.runAsync(db.close);
      },
      timeout: const Timeout(Duration(seconds: 60)),
    );
  }
}
