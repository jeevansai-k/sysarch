import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show MaterialPage;

import 'design/components/controls.dart';
import 'design/layout/app_page.dart';
import 'design/tokens/app_metrics.dart';
import 'features/learn/learn_screen.dart';
import 'features/notes/notes_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/today/today_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter buildRouter({String initialLocation = '/today'}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/today', builder: (_, _) => const TodayScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/learn',
              builder: (_, _) => const LearnScreen(),
              routes: [
                GoRoute(
                  path: 'topic/:topicId',
                  pageBuilder: (context, state) {
                    final child = LearnScreen(
                      selectedTopicId: state.pathParameters['topicId'],
                      sectionId: state.uri.queryParameters['section'],
                    );
                    // Desktop split view swaps the reader in place.
                    if (LayoutSize.fromContext(context) ==
                        LayoutSize.expanded) {
                      return NoTransitionPage<void>(
                        key: state.pageKey,
                        child: child,
                      );
                    }
                    return MaterialPage<void>(key: state.pageKey, child: child);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/notes', builder: (_, _) => const NotesScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'about',
          parentNavigatorKey: rootNavigatorKey,
          builder: (_, _) => const AboutScreen(),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => AppPage(
    title: 'Not found',
    largeTitle: false,
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: CupertinoIcons.compass,
          title: 'This page does not exist',
          action: AppButton(
            label: 'Go to Today',
            style: AppButtonStyle.tinted,
            onPressed: () => context.go('/today'),
          ),
        ),
      ),
    ],
  ),
);

final routerProvider = Provider<GoRouter>((ref) {
  final router = buildRouter();
  ref.onDispose(router.dispose);
  return router;
});
