import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/db/app_database.dart' show DailyActivityRow;
import '../../design/components/controls.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/services/reading_rule.dart';
import '../common/text_utils.dart';
import '../today/today_screen.dart' show Eyebrow, TodayCard, formatDate;

/// Totals over a run of study days.
class ActivityTotals {
  const ActivityTotals({
    this.minutes = 0,
    this.sections = 0,
    this.reviews = 0,
    this.quizAnswers = 0,
    this.exercises = 0,
    this.activeDays = 0,
  });
  final int minutes;
  final int sections;
  final int reviews;
  final int quizAnswers;
  final int exercises;
  final int activeDays;
}

/// Study minutes per day for the last [days] study days (oldest first),
/// with totals. Days without a row count as zero.
({List<int> minutes, ActivityTotals totals}) lastDays(
  List<DailyActivityRow> rows,
  DateTime now, {
  int days = 30,
}) {
  final byDay = {for (final r in rows) r.day: r};
  final today = studyDay(now);
  final minutes = <int>[];
  var sections = 0, reviews = 0, quiz = 0, exercises = 0, active = 0;
  for (var i = days - 1; i >= 0; i--) {
    final d = DateTime(today.year, today.month, today.day - i);
    final r = byDay[studyDayKey(d.add(const Duration(hours: 12)))];
    minutes.add(((r?.studySeconds ?? 0) / 60).round());
    if (r == null) continue;
    sections += r.sectionsRead;
    reviews += r.reviews;
    quiz += r.quizAnswers;
    exercises += r.exercisesCompleted;
    if (r.reviews + r.sectionsRead + r.quizAnswers + r.exercisesCompleted > 0) {
      active++;
    }
  }
  return (
    minutes: minutes,
    totals: ActivityTotals(
      minutes: minutes.fold(0, (a, b) => a + b),
      sections: sections,
      reviews: reviews,
      quizAnswers: quiz,
      exercises: exercises,
      activeDays: active,
    ),
  );
}

/// Streaks, the last 30 days of study, recall and what is coming up.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.text;
    final now = ref.watch(clockProvider).now();
    final streak = ref.watch(streakProvider);
    final rows = ref.watch(activityProvider).value ?? const [];
    final recall = ref.watch(retentionProvider).value;
    final review = ref.watch(reviewSummaryProvider).value;
    final course = ref.watch(courseProvider).value;
    final month = lastDays(rows, now);
    final tot = month.totals;
    final first = DateTime(now.year, now.month, now.day - 29);

    Widget gap() => const SizedBox(height: AppSpace.md);

    return AppPage(
      title: 'Insights',
      largeTitle: false,
      maxContentWidth: 720,
      slivers: [
        SliverPadding(
          padding: contentPadding(
            context,
            maxWidth: 720,
          ).copyWith(top: AppSpace.md),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'Streak',
                      value: plural(streak.current, 'day'),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: _Stat(
                      label: 'Best',
                      value: plural(streak.best, 'day'),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: _Stat(
                      label: 'Active days',
                      value: '${tot.activeDays} of 30',
                    ),
                  ),
                ],
              ),
              gap(),
              TodayCard(
                semanticLabel:
                    'Last 30 days: ${plural(tot.minutes, 'minute')} of study, '
                    '${plural(tot.sections, 'section')} read, '
                    '${plural(tot.reviews, 'review')}, '
                    '${plural(tot.quizAnswers, 'quiz answer')}, '
                    '${plural(tot.exercises, 'exercise')} finished.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Eyebrow(
                      'Last 30 days',
                      icon: CupertinoIcons.chart_bar,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${plural(tot.minutes, 'minute')} of study',
                      style: t.headline,
                    ),
                    const SizedBox(height: AppSpace.sm),
                    _Bars(values: month.minutes, color: c.tint, height: 72),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          formatDate(first, now),
                          style: t.caption.copyWith(color: c.secondaryLabel),
                        ),
                        const Spacer(),
                        Text(
                          'Today',
                          style: t.caption.copyWith(color: c.secondaryLabel),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Wrap(
                      spacing: AppSpace.md,
                      runSpacing: 4,
                      children: [
                        _Fact(plural(tot.sections, 'section'), 'read'),
                        _Fact(plural(tot.reviews, 'review'), 'done'),
                        _Fact(plural(tot.quizAnswers, 'quiz answer'), ''),
                        _Fact(plural(tot.exercises, 'exercise'), 'finished'),
                      ],
                    ),
                  ],
                ),
              ),
              gap(),
              TodayCard(
                semanticLabel: recall == null || recall.total == 0
                    ? 'Recall: no reviews in the last 30 days.'
                    : 'Recall: ${_pct(recall.recalled, recall.total)} percent '
                          'of ${plural(recall.total, 'review')} rated Good or '
                          'Easy in the last 30 days.',
                child: Row(
                  children: [
                    ProgressRing(
                      value: recall == null || recall.total == 0
                          ? 0
                          : recall.recalled / recall.total,
                      size: 56,
                      stroke: 6,
                      color: c.success,
                      child: Text(
                        recall == null || recall.total == 0
                            ? '–'
                            : '${_pct(recall.recalled, recall.total)}%',
                        style: t.footnote.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Eyebrow(
                            'Recall',
                            icon: CupertinoIcons.lightbulb,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            recall == null || recall.total == 0
                                ? 'No reviews yet'
                                : 'Remembered ${recall.recalled} of '
                                      '${plural(recall.total, 'card')}',
                            style: t.headline,
                          ),
                          Text(
                            'Reviews rated Good or Easy in the last 30 days. '
                            'Around 80–90% means the spacing suits you.',
                            style: t.subheadline.copyWith(
                              color: c.secondaryLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (review != null) ...[
                gap(),
                TodayCard(
                  semanticLabel:
                      'Coming up: ${plural(review.due, 'card')} due now and '
                      '${plural(review.forecast.fold(0, (a, b) => a + b), 'card')} '
                      'due over the next 14 days.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Eyebrow('Coming up', icon: CupertinoIcons.calendar),
                      const SizedBox(height: 6),
                      Text(
                        '${plural(review.due, 'card')} due now',
                        style: t.headline,
                      ),
                      Text(
                        'Cards due on each of the next 14 days',
                        style: t.subheadline.copyWith(color: c.secondaryLabel),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      _Bars(
                        values: review.forecast,
                        color: c.warning,
                        height: 56,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Tomorrow',
                            style: t.caption.copyWith(color: c.secondaryLabel),
                          ),
                          const Spacer(),
                          Text(
                            'In 14 days',
                            style: t.caption.copyWith(color: c.secondaryLabel),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              if (course != null) ...[
                gap(),
                TodayCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Eyebrow(
                        'Progress by part',
                        icon: CupertinoIcons.square_stack_3d_up,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      for (final p in course.parts)
                        if (course.partLessons(p.id) case final n
                            when n.total > 0)
                          Semantics(
                            label:
                                '${p.title}: ${n.done} of '
                                '${plural(n.total, 'lesson')} read',
                            excludeSemantics: true,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpace.xs,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          p.code.isEmpty
                                              ? p.title
                                              : '${p.code}  ${p.title}',
                                          style: t.subheadline,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        '${n.done}/${n.total}',
                                        style: t.footnote.copyWith(
                                          color: c.secondaryLabel,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: SizedBox(
                                      height: 6,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ColoredBox(color: c.fill),
                                          FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: n.done / n.total,
                                            child: ColoredBox(
                                              color: n.done == n.total
                                                  ? c.success
                                                  : c.tint,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.xl),
            ],
          ),
        ),
      ],
    );
  }
}

int _pct(int a, int b) => b == 0 ? 0 : (a * 100 / b).round();

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return TodayCard(
      semanticLabel: '$label: $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: t.footnote.copyWith(color: c.secondaryLabel),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: t.title3),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.suffix);
  final String value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (suffix.isNotEmpty) TextSpan(text: ' $suffix'),
        ],
      ),
      style: t.footnote.copyWith(color: c.secondaryLabel),
    );
  }
}

/// Simple bar chart; the tallest bar fills [height]. Zero days show a stub.
class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.color, this.height = 64});
  final List<int> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = values.fold(0, (a, b) => b > a ? b : a);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final v in values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Container(
                    height: top == 0 || v == 0
                        ? 3
                        : (v / top * height).clamp(3, height),
                    decoration: BoxDecoration(
                      color: v == 0 ? c.fill : color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
