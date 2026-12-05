import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show showLicensePage;

import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../core/app_info.dart';
import '../../data/repositories/settings_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/components/overlays.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    final c = context.colors;
    return AppPage(
      title: 'Settings',
      maxContentWidth: 640,
      slivers: [
        SliverPadding(
          padding: contentPadding(context, maxWidth: 640),
          sliver: SliverList.list(
            children: [
              InsetSection(
                header: 'Study',
                footer:
                    'Today recommends lessons from your path and estimates '
                    'when you will finish at your daily goal.',
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.md,
                      AppSpace.sm,
                      AppSpace.md,
                      AppSpace.xs,
                    ),
                    child: Text('Daily goal', style: context.text.body),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.sm,
                      0,
                      AppSpace.sm,
                      AppSpace.sm,
                    ),
                    child: AppSegmented<int>(
                      label: 'Daily goal',
                      values: {
                        for (final m in AppSettings.goalChoices) m: '$m min',
                      },
                      selected:
                          AppSettings.goalChoices.contains(s.dailyGoalMinutes)
                          ? s.dailyGoalMinutes
                          : 40,
                      onChanged: (v) =>
                          ctl.update((x) => x.copyWith(dailyGoalMinutes: v)),
                    ),
                  ),
                  ListRow(
                    title: 'Study path',
                    subtitle: s.studyPath.label,
                    onTap: () => _pickPath(context, ref),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.md,
                      AppSpace.sm,
                      AppSpace.md,
                      AppSpace.xs,
                    ),
                    child: Text(
                      'New recall cards per day',
                      style: context.text.body,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.sm,
                      0,
                      AppSpace.sm,
                      AppSpace.sm,
                    ),
                    child: AppSegmented<int>(
                      label: 'New recall cards per day',
                      values: const {10: '10', 15: '15', 25: '25'},
                      selected: const [10, 15, 25].contains(s.newCardsPerDay)
                          ? s.newCardsPerDay
                          : 15,
                      onChanged: (v) =>
                          ctl.update((x) => x.copyWith(newCardsPerDay: v)),
                    ),
                  ),
                ],
              ),
              InsetSection(
                header: 'Reminders',
                footer: _desktopTimer
                    ? 'One reminder a day: cards due, or a nudge to study if '
                          'you have not yet. It appears while Sysarch is open.'
                    : 'One reminder a day: cards due, or a nudge to study if '
                          'you have not yet.',
                children: [
                  SwitchRow(
                    title: 'Daily reminder',
                    value: s.remindersOn,
                    onChanged: (v) => _setReminders(context, ref, v),
                  ),
                  if (s.remindersOn)
                    ListRow(
                      title: 'Time',
                      subtitle: formatMinutes(context, s.reminderMinutes),
                      onTap: () => _pickReminderTime(context, ref),
                    ),
                  if (ref.watch(notificationPermissionProvider).value
                      case final allowed?)
                    ListRow(
                      title: 'Notifications',
                      subtitle: allowed
                          ? 'Allowed'
                          : 'Not allowed. Tap to ask again.',
                      chevron: !allowed,
                      leading: TintedIcon(
                        icon: allowed
                            ? CupertinoIcons.bell
                            : CupertinoIcons.bell_slash,
                        color: allowed ? c.success : c.warning,
                      ),
                      onTap: allowed
                          ? null
                          : () async {
                              await ref
                                  .read(reminderSchedulerProvider)
                                  .requestPermission();
                              ref.invalidate(notificationPermissionProvider);
                            },
                    ),
                ],
              ),
              InsetSection(
                header: 'Privacy',
                footer:
                    'Your notes and progress stay on this device. Usage '
                    'events are coarse, such as "finished a quiz", and never '
                    'include your notes or answers. Sysarch has no analytics '
                    'service yet, so nothing is sent anywhere. Crash reports '
                    'are not collected.',
                children: [
                  SwitchRow(
                    title: 'Share anonymous usage',
                    subtitle: 'Off by default',
                    value: s.analyticsOn,
                    onChanged: (v) => _setAnalytics(ref, v),
                  ),
                ],
              ),
              InsetSection(
                header: 'Appearance',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.sm),
                    child: AppSegmented<AppearanceMode>(
                      label: 'Appearance',
                      values: const {
                        AppearanceMode.system: 'System',
                        AppearanceMode.light: 'Light',
                        AppearanceMode.dark: 'Dark',
                      },
                      selected: s.appearance,
                      onChanged: (v) =>
                          ctl.update((x) => x.copyWith(appearance: v)),
                    ),
                  ),
                ],
              ),
              InsetSection(
                header: 'Reading',
                footer: 'Lesson text also follows your system text size.',
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.md,
                      AppSpace.sm,
                      AppSpace.md,
                      AppSpace.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Text size', style: context.text.body),
                        ),
                        Text(
                          '${(s.readingScale * 100).round()}%',
                          style: context.text.body.copyWith(
                            color: c.secondaryLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.sm,
                      0,
                      AppSpace.sm,
                      AppSpace.sm,
                    ),
                    child: Semantics(
                      label: 'Lesson text size',
                      child: CupertinoSlider(
                        value: s.readingScale,
                        min: AppSettings.minReadingScale,
                        max: AppSettings.maxReadingScale,
                        divisions: 11,
                        activeColor: c.tint,
                        onChanged: (v) =>
                            ctl.update((x) => x.copyWith(readingScale: v)),
                      ),
                    ),
                  ),
                ],
              ),
              InsetSection(
                header: 'Accessibility',
                footer:
                    'Motion and transparency also follow your system settings.',
                children: [
                  SwitchRow(
                    title: 'Reduce motion',
                    subtitle: 'Cross-fades instead of sliding and springs',
                    value: s.reduceMotion,
                    onChanged: (v) =>
                        ctl.update((x) => x.copyWith(reduceMotion: v)),
                  ),
                  SwitchRow(
                    title: 'Reduce transparency',
                    subtitle: 'Solid bars instead of translucent glass',
                    value: s.reduceTransparency,
                    onChanged: (v) =>
                        ctl.update((x) => x.copyWith(reduceTransparency: v)),
                  ),
                ],
              ),
              InsetSection(
                header: 'About',
                children: [
                  ListRow(
                    title: 'About Sysarch',
                    leading: TintedIcon(
                      icon: CupertinoIcons.info,
                      color: c.tint,
                    ),
                    onTap: () => context.push('/settings/about'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

bool get _desktopTimer =>
    defaultTargetPlatform == TargetPlatform.linux ||
    defaultTargetPlatform == TargetPlatform.windows;

/// "19:00" or "7:00 PM", following the system's 24-hour setting.
String formatMinutes(BuildContext context, int minutes) {
  final h = minutes ~/ 60, m = (minutes % 60).toString().padLeft(2, '0');
  if (MediaQuery.alwaysUse24HourFormatOf(context)) {
    return '${h.toString().padLeft(2, '0')}:$m';
  }
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:$m ${h < 12 ? 'AM' : 'PM'}';
}

Future<void> _setReminders(BuildContext context, WidgetRef ref, bool on) async {
  if (on) {
    final allowed = await ref
        .read(reminderSchedulerProvider)
        .requestPermission();
    if (!allowed) {
      if (context.mounted) {
        showToast(
          context,
          'Notifications are off for Sysarch. Allow them in system settings.',
          icon: CupertinoIcons.bell_slash,
        );
      }
      return;
    }
  }
  await ref
      .read(settingsProvider.notifier)
      .update((x) => x.copyWith(remindersOn: on));
}

Future<void> _setAnalytics(WidgetRef ref, bool on) async {
  await ref
      .read(settingsProvider.notifier)
      .update((x) => x.copyWith(analyticsOn: on));
  // Withdrawing consent clears the queue and the install ID.
  if (!on) await ref.read(analyticsRepositoryProvider).withdraw();
}

void _pickReminderTime(BuildContext context, WidgetRef ref) {
  final current = ref.read(settingsProvider).reminderMinutes;
  var picked = current;
  showPanel<void>(
    context,
    title: 'Reminder time',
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
          SizedBox(
            height: 200,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              use24hFormat: MediaQuery.alwaysUse24HourFormatOf(ctx),
              minuteInterval: 5,
              initialDateTime: DateTime(
                2000,
                1,
                1,
                current ~/ 60,
                current % 60 - current % 5,
              ),
              onDateTimeChanged: (d) => picked = d.hour * 60 + d.minute,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          AppButton(
            label: 'Done',
            onPressed: () {
              ref
                  .read(settingsProvider.notifier)
                  .update((x) => x.copyWith(reminderMinutes: picked));
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    ),
  );
}

void _pickPath(BuildContext context, WidgetRef ref) {
  showPanel<void>(
    context,
    title: 'Study path',
    builder: (ctx) {
      final current = ref.read(settingsProvider).studyPath;
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpace.md,
          0,
          AppSpace.md,
          AppSpace.lg,
        ),
        children: [
          for (final p in StudyPath.values)
            ListRow(
              title: p.label,
              subtitle: p.description,
              chevron: false,
              selected: p == current,
              trailing: p == current
                  ? Icon(
                      CupertinoIcons.checkmark_alt,
                      color: ctx.colors.tint,
                      size: 20,
                    )
                  : null,
              onTap: () {
                ref
                    .read(settingsProvider.notifier)
                    .update((x) => x.copyWith(studyPath: p));
                Navigator.of(ctx).pop();
              },
            ),
        ],
      );
    },
  );
}

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(contentInfoProvider).value;
    final c = context.colors;
    final t = context.text;
    return AppPage(
      title: 'About',
      maxContentWidth: 640,
      slivers: [
        SliverPadding(
          padding: contentPadding(context, maxWidth: 640),
          sliver: SliverList.list(
            children: [
              const SizedBox(height: AppSpace.md),
              Center(
                child: Semantics(
                  label: 'Sysarch app icon',
                  image: true,
                  child: Image.asset(
                    'assets/branding/sysarch-icon.png',
                    width: 96,
                    height: 96,
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Center(child: Text(appName, style: t.title2)),
              Center(
                child: Text(
                  'Version $appVersion',
                  style: t.subheadline.copyWith(color: c.secondaryLabel),
                ),
              ),
              InsetSection(
                header: 'Course',
                footer:
                    'Lessons, diagrams, questions and exercises are original '
                    'Sysarch material. The books are cited by chapter and '
                    'page as recommended reading.',
                children: [
                  const ListRow(
                    title: 'Recommended reading',
                    subtitle:
                        'Designing Data-Intensive Applications · System '
                        'Design Interview Vol. 1 and 2 · Software '
                        'Engineering at Google',
                    chevron: false,
                  ),
                  ListRow(
                    title: 'Content version',
                    subtitle: info?.contentVersion ?? '—',
                    chevron: false,
                  ),
                ],
              ),
              const _Attribution(),
              InsetSection(
                header: 'Legal',
                children: [
                  ListRow(
                    title: 'Open-source licenses',
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: appName,
                      applicationVersion: appVersion,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/content/attribution.json'),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final a = jsonDecode(snap.data!) as Map<String, Object?>;
        final changes = (a['changes'] as List).cast<String>();
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
            0,
          ),
          child: Text(
            '${a['copyright']}. Licensed under ${a['license']}.\n\nChanges: ${changes.join(' ')}\n\n${a['notAffiliated']}',
            style: context.text.footnote.copyWith(color: c.secondaryLabel),
          ),
        );
      },
    );
  }
}
