import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// App router. Phase 2 replaces the placeholder with the tab shell
/// (`StatefulShellRoute`) described in plan.md §10.3.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/today',
    routes: [
      GoRoute(
        path: '/today',
        builder: (context, state) => const _PlaceholderScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Sysarch',
          semanticsLabel: 'Sysarch, setup in progress',
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
