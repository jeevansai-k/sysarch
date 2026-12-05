import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/db/app_database.dart' show DailyActivityRow, TopicVisitRow;
import '../../data/repositories/settings_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/pressable.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/services/course_progress.dart';
import '../../domain/services/reading_rule.dart';
import '../common/link_actions.dart';
import '../common/text_utils.dart';
import '../review/review_card.dart';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatToday(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

String formatDate(DateTime d, DateTime now) {
  final base = '${d.day} ${_months[d.month - 1]}';
  return d.year == now.year ? base : '$base ${d.year}';
}

/// What Today suggests first: the lesson last opened if it is not finished,
/// otherwise the next unfinished lesson on the learner's study path.
({TopicSummary lesson, String? sectionId, bool resume})? nextStep(
  CourseOverview course,
  TopicVisitRow? visit,
  StudyPath path,
) {
  if (visit != null) {
    final l = course.lessonById[visit.topicId];
    if (l != null && l.available && !course.lessonDone(l.id)) {
      return (lesson: l, sectionId: visit.sectionId, resume: true);
    }
  }
  final next = course.nextLesson(
    path: (l) => path.includes(code: l.code, core: l.isCore),
  );
  return next == null ? null : (lesson: next, sectionId: null, resume: false);
}

/// Estimated finish date for the study path at the daily goal.
/// Lesson minutes plus ~30% for checks, quizzes and exercises.
DateTime? estimateFinish(
  CourseOverview course,
  StudyPath path,
  int goalMinutes,
  DateTime now,
) {
  final minutes = course.lessons
      .where(
        (l) =>
            path.includes(code: l.code, core: l.isCore) &&
            !course.lessonDone(l.id),
      )
      .fold(0, (n, l) => n + l.estMinutes);
  if (minutes == 0 || goalMinutes <= 0) return null;
  final days = (minutes * 1.3 / goalMinutes).ceil();
  return DateTime(now.year, now.month, now.day).add(Duration(days: days));
}

/// Today tab: what to study now, the daily goal and course progress.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider);
    final visit = ref.watch(lastVisitProvider).value;
    final settings = ref.watch(settingsProvider);
    final activity = ref.watch(activityProvider).value ?? const [];
    final now = ref.watch(clockProvider).now();
    final compact = LayoutSize.fromContext(context) == LayoutSize.compact;
    final pad = contentPadding(context);

    final List<Widget> slivers = switch (course) {
      AsyncData(value: final o) => [
        SliverPadding(
          padding: pad.copyWith(top: AppSpace.md),
          sliver: SliverList.list(
            children: [
              const _UpgradeNotice(),
              _ContinueCard(course: o, visit: visit, path: settings.studyPath),
              const SizedBox(height: AppSpace.md),
              const ReviewTodayCard(),
              _GoalCard(
                course: o,
                settings: settings,
                activity: activity,
                now: now,
              ),
              const SizedBox(height: AppSpace.md),
              const _StreakCard(),
              const SizedBox(height: AppSpace.md),
              _ProgressCard(course: o),
              const SizedBox(height: AppSpace.md),
              _UpNextCard(course: o, visit: visit, path: settings.studyPath),
              const SizedBox(height: AppSpace.xl),
            ],
          ),
        ),
      ],
      AsyncError() => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: CupertinoIcons.exclamationmark_circle,
            title: 'Something went wrong',
            message: 'Your progress could not be loaded.',
            action: AppButton(
              label: 'Try again',
              style: AppButtonStyle.tinted,
              onPressed: () => ref.invalidate(courseProvider),
            ),
          ),
        ),
      ],
      _ => [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: AppSpinner()),
        ),
      ],
    };

    return AppPage(
      title: 'Today',
      subtitle: formatToday(now),
      showBack: false,
      actions: [
        if (compact)
          AppIconButton(
            icon: CupertinoIcons.gear,
            label: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
      ],
      slivers: slivers,
    );
  }
}

class TodayCard extends StatelessWidget {
  const TodayCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final box = DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surface,
        shape: AppRadii.shape(AppRadii.card),
      ),
      child: Padding(padding: const EdgeInsets.all(AppSpace.md), child: child),
    );
    if (onTap == null) {
      return Semantics(container: true, label: semanticLabel, child: box);
    }
    return Pressable(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      excludeSemantics: semanticLabel != null,
      pressedScale: 0.98,
      hoverFill: false,
      borderRadius: AppRadii.card,
      child: box,
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: c.tint),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: context.text.footnote.copyWith(
              color: c.secondaryLabel,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// One-time note after upgrading from the System Design Primer content.
class _UpgradeNotice extends ConsumerStatefulWidget {
  const _UpgradeNotice();
  @override
  ConsumerState<_UpgradeNotice> createState() => _UpgradeNoticeState();
}

class _UpgradeNoticeState extends ConsumerState<_UpgradeNotice> {
  bool? _pending;

  @override
  void initState() {
    super.initState();
    ref.read(settingsRepositoryProvider).getRaw('courseUpgradeNotice').then((
      v,
    ) {
      if (mounted) setState(() => _pending = v == 'pending');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_pending != true) return const SizedBox.shrink();
    final c = context.colors;
    final t = context.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: TodayCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('New', icon: CupertinoIcons.sparkles),
            const SizedBox(height: 8),
            Text('Sysarch is now a complete course', style: t.title3),
            const SizedBox(height: 4),
            Text(
              'The lessons were rewritten as one course covering four books, '
              'with quizzes and design exercises. Reading progress from the '
              'old lessons could not carry over; your notes are kept.',
              style: t.subheadline.copyWith(color: c.secondaryLabel),
            ),
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: 'Got it',
              style: AppButtonStyle.tinted,
              onPressed: () {
                ref
                    .read(settingsRepositoryProvider)
                    .setRaw('courseUpgradeNotice', 'done');
                setState(() => _pending = false);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({
    required this.course,
    required this.visit,
    required this.path,
  });
  final CourseOverview course;
  final TopicVisitRow? visit;
  final StudyPath path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.text;
    final step = nextStep(course, visit, path);
    if (step == null) {
      return TodayCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Course', icon: CupertinoIcons.rosette),
            const SizedBox(height: 8),
            Text(
              course.lessonsAvailable == 0
                  ? 'Lessons are on their way'
                  : 'You have finished every lesson on this path',
              style: t.title3,
            ),
            const SizedBox(height: 4),
            Text(
              'Review your cards, retake quizzes, or try the final exam.',
              style: t.subheadline.copyWith(color: c.secondaryLabel),
            ),
          ],
        ),
      );
    }
    final l = step.lesson;
    final module = course.moduleById[l.moduleId];
    final value = course.lessonValue(l.id);
    final detail = step.sectionId == null
        ? null
        : ref.watch(topicDetailProvider(l.id)).value;
    final section = detail?.sections
        .where((s) => s.id == step.sectionId)
        .firstOrNull;
    final sectionTitle = section == null || section.level == 0
        ? null
        : displaySectionTitle(section.title);
    final label = step.resume ? 'Continue lesson' : 'Next lesson';
    return TodayCard(
      onTap: () => goToTopic(
        context,
        l.id,
        sectionId: step.resume ? step.sectionId : null,
      ),
      semanticLabel:
          '$label ${l.code}: ${l.title}'
          '${sectionTitle == null ? '' : ', $sectionTitle'}, '
          '${(value * 100).floor()} percent',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(label, icon: CupertinoIcons.book),
                const SizedBox(height: 8),
                Text('${l.code}  ${l.title}', style: t.title3),
                const SizedBox(height: 2),
                Text(
                  sectionTitle ??
                      [
                        if (module != null) module.title,
                        '${l.estMinutes} min',
                      ].join(' · '),
                  style: t.subheadline.copyWith(color: c.secondaryLabel),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          ProgressRing(
            value: value,
            size: 44,
            stroke: 5,
            child: Text(
              '${(value * 100).floor()}%',
              style: t.caption.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.course,
    required this.settings,
    required this.activity,
    required this.now,
  });
  final CourseOverview course;
  final AppSettings settings;
  final List<DailyActivityRow> activity;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final today = studyDayKey(now);
    final row = activity.where((a) => a.day == today).firstOrNull;
    final minutes = ((row?.studySeconds ?? 0) / 60).floor();
    final goal = settings.dailyGoalMinutes;
    final value = goal == 0 ? 0.0 : (minutes / goal).clamp(0.0, 1.0);
    final finish = estimateFinish(course, settings.studyPath, goal, now);
    final met = minutes >= goal;
    return TodayCard(
      onTap: () => context.push('/settings'),
      semanticLabel:
          'Daily goal: $minutes of $goal minutes today. '
          '${finish == null ? '' : 'At this pace you finish ${settings.studyPath.label} by ${formatDate(finish, now)}.'}',
      child: Row(
        children: [
          ProgressRing(
            value: value,
            size: 56,
            stroke: 6,
            color: met ? c.success : null,
            child: Icon(
              met ? CupertinoIcons.checkmark_alt : CupertinoIcons.timer,
              size: 20,
              color: met ? c.success : c.tint,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Daily goal', icon: CupertinoIcons.timer),
                const SizedBox(height: 6),
                Text(
                  met
                      ? 'Goal met: $minutes min today'
                      : '$minutes of $goal min today',
                  style: t.headline,
                ),
                if (finish != null)
                  Text(
                    '${settings.studyPath.label}: done by '
                    '${formatDate(finish, now)} at $goal min a day',
                    style: t.subheadline.copyWith(color: c.secondaryLabel),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Streak with the last seven study days as dots. Opens Insights.
class _StreakCard extends ConsumerWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.text;
    final s = ref.watch(streakProvider);
    final headline = s.current == 0
        ? 'No streak yet'
        : '${plural(s.current, 'day')} in a row';
    final detail = s.activeToday
        ? 'Studied today. Best: ${plural(s.best, 'day')}.'
        : s.current > 0
        ? 'Study today to keep it going.'
        : 'Read a section or review a card to start one.';
    final activeDays = s.week.where((d) => d.active).length;
    return TodayCard(
      onTap: () => context.push('/insights'),
      semanticLabel:
          'Streak: $headline. $detail Active on $activeDays of the last '
          '7 days. Opens insights.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Eyebrow('Streak', icon: CupertinoIcons.flame),
          const SizedBox(height: 6),
          Text(headline, style: t.headline),
          Text(detail, style: t.subheadline.copyWith(color: c.secondaryLabel)),
          const SizedBox(height: AppSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final d in s.week)
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: d.active ? c.success : c.fill,
                        border: d.isToday
                            ? Border.all(color: c.tint, width: 2)
                            : null,
                      ),
                      child: d.active
                          ? Icon(
                              CupertinoIcons.checkmark_alt,
                              size: 14,
                              color: c.onTint,
                            )
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _dayLetters[d.day.weekday - 1],
                      style: t.caption.copyWith(
                        color: d.isToday ? c.label : c.secondaryLabel,
                        fontWeight: d.isToday ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.course});
  final CourseOverview course;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final pct = (course.overall * 100).floor();
    final completedModules = course.modules
        .where((m) => course.moduleProgress(m).status == CourseStatus.completed)
        .length;
    return TodayCard(
      onTap: () => context.go('/learn'),
      semanticLabel:
          'Course progress: $pct percent. ${course.lessonsDone} of '
          '${course.lessons.length} lessons, $completedModules of '
          '${course.modules.length} modules complete.',
      child: Row(
        children: [
          ProgressRing(
            value: course.overall,
            size: 56,
            stroke: 6,
            child: Text(
              '$pct%',
              style: t.footnote.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Your progress', icon: CupertinoIcons.chart_bar),
                const SizedBox(height: 6),
                Text(
                  '${course.lessonsDone} of '
                  '${plural(course.lessons.length, 'lesson')}',
                  style: t.headline,
                ),
                Text(
                  '$completedModules of ${plural(course.modules.length, 'module')} '
                  'complete. A lesson counts when you have read it, not opened it.',
                  style: t.subheadline.copyWith(color: c.secondaryLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpNextCard extends StatelessWidget {
  const _UpNextCard({
    required this.course,
    required this.visit,
    required this.path,
  });
  final CourseOverview course;
  final TopicVisitRow? visit;
  final StudyPath path;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final first = nextStep(course, visit, path)?.lesson.id;
    final upcoming = course.lessons
        .where(
          (l) =>
              l.available &&
              l.id != first &&
              !course.lessonDone(l.id) &&
              path.includes(code: l.code, core: l.isCore),
        )
        .take(3)
        .toList();
    if (upcoming.isEmpty) return const SizedBox.shrink();
    return TodayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Eyebrow('Up next', icon: CupertinoIcons.arrow_right_circle),
          const SizedBox(height: 4),
          for (final l in upcoming)
            Pressable(
              onPressed: () => goToTopic(context, l.id),
              semanticLabel:
                  'Lesson ${l.code}, ${l.title}, ${l.estMinutes} minutes',
              excludeSemantics: true,
              minTouchTarget: true,
              borderRadius: AppRadii.cell,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        l.code,
                        style: t.footnote.copyWith(
                          color: c.secondaryLabel,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.body,
                      ),
                    ),
                    Text(
                      '${l.estMinutes} min',
                      style: t.footnote.copyWith(color: c.secondaryLabel),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
