import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/app.dart';

void main() {
  testWidgets('app boots to the placeholder screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SysarchApp()));
    await tester.pumpAndSettle();
    expect(find.text('Sysarch'), findsOneWidget);
  });
}
