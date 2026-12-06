import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';

/// First launch, three short steps (plan.md §11): welcome, study path and
/// daily goal, privacy. Notification permission is not asked here; it is
/// asked after the first review session.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  StudyPath _path = StudyPath.complete;
  int _goal = 40;
  bool _analytics = false;

  Future<void> _finish() async {
    await ref
        .read(settingsProvider.notifier)
        .update(
          (x) => x.copyWith(
            studyPath: _path,
            dailyGoalMinutes: _goal,
            analyticsOn: _analytics,
            onboarded: true,
          ),
        );
    await trackEvent(ref, 'onboarding_completed', {
      'path': _path.name,
      'goal': _goal,
    });
    if (mounted) context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final steps = [_welcome(context), _plan(context), _privacy(context)];
    return ColoredBox(
      color: c.background,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.lg,
                AppSpace.lg,
                AppSpace.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    label: 'Step ${_step + 1} of 3',
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _step ? 20 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _step ? c.tint : c.fillStrong,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Duration(
                        milliseconds: context.reduceMotion ? 0 : 220,
                      ),
                      child: SingleChildScrollView(
                        key: ValueKey(_step),
                        child: steps[_step],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  AppButton(
                    label: _step == 2 ? 'Start learning' : 'Continue',
                    expand: true,
                    onPressed: _step == 2
                        ? _finish
                        : () => setState(() => _step++),
                  ),
                  // One fixed slot, so Continue never moves between steps.
                  SizedBox(
                    height: 56,
                    child: _step == 0
                        ? Center(
                            child: Text(
                              'Takes under a minute. You can change everything '
                              'later in Settings.',
                              textAlign: TextAlign.center,
                              style: t.footnote.copyWith(
                                color: c.secondaryLabel,
                              ),
                            ),
                          )
                        : Align(
                            alignment: Alignment.topCenter,
                            child: AppButton(
                              label: 'Back',
                              style: AppButtonStyle.plain,
                              expand: true,
                              onPressed: () => setState(() => _step--),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcome(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    Widget feature(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintedIcon(icon: icon, color: c.tint),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.headline),
                Text(
                  body,
                  style: t.subheadline.copyWith(color: c.secondaryLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.lg),
        Center(
          child: Semantics(
            label: 'Sysarch app icon',
            image: true,
            child: Image.asset(
              'assets/branding/sysarch-icon.png',
              width: 88,
              height: 88,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Semantics(
          header: true,
          child: Text(
            'Welcome to Sysarch',
            textAlign: TextAlign.center,
            style: t.title1,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          'A complete system design course that works offline.',
          textAlign: TextAlign.center,
          style: t.body.copyWith(color: c.secondaryLabel),
        ),
        const SizedBox(height: AppSpace.xl),
        feature(
          CupertinoIcons.book,
          'Learn offline',
          '337 original lessons built on four classic books. No account.',
        ),
        feature(
          CupertinoIcons.arrow_2_circlepath,
          'Review daily',
          'Short spaced reviews help you keep what you read.',
        ),
        feature(
          CupertinoIcons.hammer,
          'Practice interviews',
          'Module quizzes, part exams and 24 guided design exercises.',
        ),
      ],
    );
  }

  Widget _plan(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Your study plan', style: t.title1),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          'Today suggests lessons from your path and estimates when you will '
          'finish.',
          style: t.body.copyWith(color: c.secondaryLabel),
        ),
        InsetSection(
          header: 'Path',
          children: [
            for (final p in StudyPath.values)
              ListRow(
                title: p.label,
                subtitle: p.description,
                chevron: false,
                selected: p == _path,
                trailing: p == _path
                    ? Icon(
                        CupertinoIcons.checkmark_alt,
                        color: c.tint,
                        size: 20,
                      )
                    : null,
                onTap: () => setState(() => _path = p),
              ),
          ],
        ),
        InsetSection(
          header: 'Daily goal',
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.sm),
              child: AppSegmented<int>(
                label: 'Daily goal',
                values: {for (final m in AppSettings.goalChoices) m: '$m min'},
                selected: _goal,
                onChanged: (v) => setState(() => _goal = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _privacy(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.lg),
        Center(
          child: Icon(CupertinoIcons.lock_shield, size: 56, color: c.tint),
        ),
        const SizedBox(height: AppSpace.md),
        Semantics(
          header: true,
          child: Text(
            'Your data stays here',
            textAlign: TextAlign.center,
            style: t.title1,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          'Your notes and progress stay on this device. There is no account '
          'and no sync.',
          textAlign: TextAlign.center,
          style: t.body.copyWith(color: c.secondaryLabel),
        ),
        InsetSection(
          footer:
              'Coarse events only, such as "finished a quiz". Never your '
              'notes or answers. Sysarch has no analytics service yet, so '
              'nothing is sent anywhere.',
          children: [
            SwitchRow(
              title: 'Share anonymous usage',
              subtitle: 'Optional, off by default',
              value: _analytics,
              onChanged: (v) => setState(() => _analytics = v),
            ),
          ],
        ),
      ],
    );
  }
}
