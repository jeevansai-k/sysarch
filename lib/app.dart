import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/providers.dart';
import 'app/reminders.dart';
import 'data/repositories/settings_repository.dart';
import 'design/components/controls.dart';
import 'design/theme/app_theme.dart';
import 'design/tokens/app_metrics.dart';
import 'router.dart';

/// Root widget: Apple-style design system on a MaterialApp host (ADR-001).
class SysarchApp extends ConsumerWidget {
  const SysarchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    ref.watch(reminderSyncProvider);
    final s = ref.watch(settingsProvider);
    final platform = defaultTargetPlatform;
    ThemeData theme(Brightness b, bool hc) => buildAppTheme(
      brightness: b,
      highContrast: hc,
      platform: platform,
      readingScale: s.readingScale,
      reduceMotion: s.reduceMotion,
      reduceTransparency: s.reduceTransparency,
    );
    return MaterialApp.router(
      title: 'Sysarch',
      debugShowCheckedModeBanner: false,
      themeMode: switch (s.appearance) {
        AppearanceMode.system => ThemeMode.system,
        AppearanceMode.light => ThemeMode.light,
        AppearanceMode.dark => ThemeMode.dark,
      },
      theme: theme(Brightness.light, false),
      darkTheme: theme(Brightness.dark, false),
      highContrastTheme: theme(Brightness.light, true),
      highContrastDarkTheme: theme(Brightness.dark, true),
      themeAnimationDuration: const Duration(milliseconds: 300),
      routerConfig: router,
      builder: (context, child) => DefaultTextStyle(
        style: context.text.body,
        child: ContentGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

/// Holds the UI until bundled content is imported. The "Preparing lessons"
/// screen appears only if the import takes longer than 400 ms.
class ContentGate extends ConsumerStatefulWidget {
  const ContentGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<ContentGate> createState() => _ContentGateState();
}

class _ContentGateState extends ConsumerState<ContentGate> {
  bool _showProgress = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _showProgress = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(contentReadyProvider);
    final c = context.colors;
    return switch (ready) {
      AsyncData() => widget.child,
      AsyncError(:final error) => ColoredBox(
        color: c.background,
        child: EmptyState(
          icon: CupertinoIcons.exclamationmark_circle,
          title: 'Lessons could not be prepared',
          message: kDebugMode
              ? '$error'
              : 'Please try again. Your progress is safe.',
          action: AppButton(
            label: 'Try again',
            style: AppButtonStyle.tinted,
            onPressed: () => ref.invalidate(contentReadyProvider),
          ),
        ),
      ),
      _ => ColoredBox(
        color: c.background,
        child: AnimatedOpacity(
          opacity: _showProgress ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppSpinner(label: 'Preparing lessons'),
                const SizedBox(height: AppSpace.sm),
                Text(
                  'Preparing lessons…',
                  style: context.text.subheadline.copyWith(
                    color: c.secondaryLabel,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    };
  }
}
