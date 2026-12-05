import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../design/components/controls.dart';
import '../../design/components/overlays.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';

/// Asked once, after the first review session ends (plan.md §11): the
/// notification permission is requested only if the learner says yes.
Future<void> maybeAskForReminders(BuildContext context, WidgetRef ref) async {
  final s = ref.read(settingsProvider);
  if (s.reminderAsked || s.remindersOn) return;
  final ctl = ref.read(settingsProvider.notifier);
  await ctl.update((x) => x.copyWith(reminderAsked: true));
  if (!context.mounted) return;
  final yes = await showPanel<bool>(
    context,
    title: 'Daily reminder',
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        0,
        AppSpace.md,
        AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Want a reminder when cards are due? One notification a day at '
            'a time you choose. You can change it in Settings.',
            style: ctx.text.body.copyWith(color: ctx.colors.secondaryLabel),
          ),
          const SizedBox(height: AppSpace.md),
          AppButton(
            label: 'Remind me',
            expand: true,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
          const SizedBox(height: AppSpace.xs),
          AppButton(
            label: 'Not now',
            style: AppButtonStyle.plain,
            expand: true,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        ],
      ),
    ),
  );
  if (yes != true) return;
  final allowed = await ref.read(reminderSchedulerProvider).requestPermission();
  if (allowed) {
    await ctl.update((x) => x.copyWith(remindersOn: true));
    if (context.mounted) {
      showToast(
        context,
        'Reminder set for 7:00 PM. Change it in Settings.',
        icon: CupertinoIcons.bell,
      );
    }
  } else if (context.mounted) {
    showToast(
      context,
      'Notifications are off for Sysarch. Allow them in system settings.',
      icon: CupertinoIcons.bell_slash,
    );
  }
}
