import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show MaterialPage;

import 'app/providers.dart';
import 'design/components/controls.dart';
import 'design/layout/app_page.dart';
import 'design/tokens/app_metrics.dart';
import 'features/insights/insights_screen.dart';
import 'features/learn/learn_screen.dart';
import 'features/notes/notes_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/practice/coverage_screen.dart';
import 'features/practice/exercise_screen.dart';
import 'features/practice/quiz_screen.dart';
import 'features/review/review_screens.dart';
import 'features/search/saved_screen.dart';
import 'features/search/search_screen.dart';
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
                  path: 'module/:moduleId',
                  pageBuilder: (context, state) {
                    final child = LearnScreen(
                      selectedModuleId: state.pathParameters['moduleId'],
                    );
                    if (LayoutSize.fromContext(context) ==
                        LayoutSize.expanded) {
                      return NoTransitionPage<void>(
                        key: state.pageKey,
                        child: child,
                      );
                    }
                    return MaterialPage<void>(key: state.pageKey, child: child);
                  },
                  routes: [
                    GoRoute(
                      path: 'quiz',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) => QuizScreen(
                        scope: ModuleQuiz(state.pathParameters['moduleId']!),
                      ),
                    ),
                    GoRoute(
                      path: 'exercise',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) => ExerciseScreen(
                        moduleId: state.pathParameters['moduleId']!,
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'exam/:partId',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, state) => QuizScreen(
                    scope: PartExam(state.pathParameters['partId']!),
                  ),
                ),
                GoRoute(
                  path: 'coverage',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, _) => const CoverageScreen(),
                ),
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
            GoRoute(
              path: '/review',
              builder: (_, _) => const ReviewHubScreen(),
              routes: [
                GoRoute(
                  path: 'session',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, state) => ReviewSessionScreen(
                    deck: state.uri.queryParameters['deck'],
                  ),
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
      path: '/search',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
    ),
    GoRoute(
      path: '/onboarding',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/insights',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const InsightsScreen(),
    ),
    GoRoute(
      path: '/saved',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SavedScreen(),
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
  // Fresh installs start with onboarding; everyone else on Today.
  final onboarded = ref.read(initialSettingsProvider).onboarded;
  final router = buildRouter(
    initialLocation: onboarded ? '/today' : '/onboarding',
  );
  ref.onDispose(router.dispose);
  return router;
});
