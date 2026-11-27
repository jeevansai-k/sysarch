import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show showLicensePage;

import '../../app/providers.dart';
import '../../core/app_info.dart';
import '../../data/repositories/settings_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../common/link_actions.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    final c = context.colors;
    return AppPage(
      title: 'Settings',
      slivers: [
        SliverPadding(
          padding: contentPadding(context, maxWidth: 640),
          sliver: SliverList.list(
            children: [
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

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(contentInfoProvider).value;
    final c = context.colors;
    final t = context.text;
    return AppPage(
      title: 'About',
      slivers: [
        SliverPadding(
          padding: contentPadding(context, maxWidth: 640),
          sliver: SliverList.list(
            children: [
              const SizedBox(height: AppSpace.md),
              Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF5856D6), Color(0xFF007AFF)],
                    ),
                    shape: AppRadii.shape(22),
                  ),
                  child: const SizedBox.square(
                    dimension: 88,
                    child: Icon(
                      CupertinoIcons.square_stack_3d_up,
                      size: 44,
                      color: Color(0xFFFFFFFF),
                    ),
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
                header: 'Content',
                children: [
                  const ListRow(
                    title: 'Source',
                    subtitle: 'The System Design Primer by Donne Martin',
                    chevron: false,
                  ),
                  ListRow(
                    title: 'License',
                    subtitle: 'Creative Commons Attribution 4.0 (CC BY 4.0)',
                    onTap: () => openExternal(
                      context,
                      'https://creativecommons.org/licenses/by/4.0/',
                    ),
                  ),
                  ListRow(
                    title: 'Upstream version',
                    subtitle: info == null
                        ? '—'
                        : '${info.upstreamCommit.substring(0, info.upstreamCommit.length.clamp(0, 7))} · ${info.upstreamDate.split('T').first}',
                    chevron: false,
                  ),
                  ListRow(
                    title: 'Content version',
                    subtitle: info?.contentVersion ?? '—',
                    chevron: false,
                  ),
                  ListRow(
                    title: 'View the original on GitHub',
                    onTap: () => openExternal(
                      context,
                      'https://github.com/donnemartin/system-design-primer',
                    ),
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
