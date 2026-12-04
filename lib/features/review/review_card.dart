import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/repositories/review_repository.dart';
import '../../design/components/controls.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../common/text_utils.dart';
import '../today/today_screen.dart';

/// Today's review card: cards due, a mini forecast and "Start review".
class ReviewTodayCard extends ConsumerWidget {
  const ReviewTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(reviewSummaryProvider).value;
    if (s == null) return const SizedBox.shrink();
    final c = context.colors;
    final t = context.text;
    final total = s.total;
    final minutes = (total * 0.4).ceil();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: TodayCard(
        semanticLabel: total == 0
            ? 'Review: all caught up'
            : 'Review: ${plural(total, 'card')} to review, about $minutes minutes',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Eyebrow('Review', icon: CupertinoIcons.arrow_2_circlepath),
            const SizedBox(height: 8),
            Text(
              total == 0
                  ? 'All caught up'
                  : '${plural(total, 'card')} · about $minutes min',
              style: t.title3,
            ),
            const SizedBox(height: 2),
            Text(
              total == 0
                  ? s.forecast.first > 0
                        ? '${plural(s.forecast.first, 'card')} due tomorrow'
                        : 'Cards from lessons you read appear here.'
                  : '${s.due} due · ${s.newAvailable} new from lessons you read',
              style: t.subheadline.copyWith(color: c.secondaryLabel),
            ),
            const SizedBox(height: AppSpace.sm),
            ForecastBars(summary: s, days: 7, height: 36),
            if (total > 0) ...[
              const SizedBox(height: AppSpace.sm),
              AppButton(
                label: 'Start review',
                icon: CupertinoIcons.play_fill,
                expand: true,
                onPressed: () => context.push('/review/session'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small labelled bars: cards due on each of the next [days] days.
class ForecastBars extends StatelessWidget {
  const ForecastBars({
    super.key,
    required this.summary,
    this.days = 14,
    this.height = 56,
  });
  final ReviewSummary summary;
  final int days;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final values = summary.forecast.take(days).toList();
    final peak = values.fold(1, (m, v) => v > m ? v : m);
    return Semantics(
      label:
          'Forecast: ${[for (final (i, v) in values.indexed) '${i == 0 ? 'tomorrow' : 'in ${i + 1} days'} $v'].join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, v) in values.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        v == 0 ? '' : '$v',
                        style: t.caption.copyWith(
                          color: c.secondaryLabel,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        height: 4 + (height - 4) * v / peak,
                        decoration: ShapeDecoration(
                          color: v == 0
                              ? c.fill
                              : c.tint.withValues(alpha: i == 0 ? 0.9 : 0.55),
                          shape: AppRadii.shape(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
