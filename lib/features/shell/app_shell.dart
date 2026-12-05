import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../design/layout/adaptive_nav.dart';

/// Tabs: Today, Course, Review and Notes. Keyboard: ⌘/Ctrl+1…n switches tabs,
/// ⌘/Ctrl+K opens search, ⌘/Ctrl+, opens Settings.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const destinations = [
    NavDestination(
      icon: CupertinoIcons.today,
      selectedIcon: CupertinoIcons.today_fill,
      label: 'Today',
    ),
    NavDestination(
      icon: CupertinoIcons.book,
      selectedIcon: CupertinoIcons.book_fill,
      label: 'Course',
    ),
    NavDestination(
      icon: CupertinoIcons.arrow_2_circlepath,
      selectedIcon: CupertinoIcons.arrow_2_circlepath_circle_fill,
      label: 'Review',
    ),
    NavDestination(
      icon: CupertinoIcons.pencil_outline,
      selectedIcon: CupertinoIcons.pencil_circle_fill,
      label: 'Notes',
    ),
  ];

  void _select(int i) =>
      shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final bindings = <ShortcutActivator, VoidCallback>{};
    final digits = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
    ];
    for (var i = 0; i < destinations.length; i++) {
      bindings[SingleActivator(digits[i], meta: true)] = () => _select(i);
      bindings[SingleActivator(digits[i], control: true)] = () => _select(i);
    }
    void settings() => context.push('/settings');
    bindings[const SingleActivator(LogicalKeyboardKey.comma, meta: true)] =
        settings;
    bindings[const SingleActivator(LogicalKeyboardKey.comma, control: true)] =
        settings;
    void search() => context.push('/search');
    bindings[const SingleActivator(LogicalKeyboardKey.keyK, meta: true)] =
        search;
    bindings[const SingleActivator(LogicalKeyboardKey.keyK, control: true)] =
        search;
    return CallbackShortcuts(
      bindings: bindings,
      child: FocusScope(
        autofocus: true,
        child: AdaptiveNavScaffold(
          destinations: destinations,
          selectedIndex: shell.currentIndex,
          onSelect: _select,
          footer: [
            (icon: CupertinoIcons.search, label: 'Search', onTap: search),
            (icon: CupertinoIcons.gear, label: 'Settings', onTap: settings),
          ],
          body: shell,
        ),
      ),
    );
  }
}
