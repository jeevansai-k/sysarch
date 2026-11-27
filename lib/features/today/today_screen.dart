import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/db/app_database.dart' show TopicVisitRow;
import '../../design/components/controls.dart';
import '../../design/components/pressable.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/services/progress_calculator.dart';
import '../common/link_actions.dart';
import '../common/text_utils.dart';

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

/// The topic the first Today card shows: the last visited one, otherwise
/// the first core topic that is not complete yet.
String? primaryTopicId(ProgressOverview overview, TopicVisitRow? visit) {
  if (visit != null && overview.topics.any((t) => t.id == visit.topicId)) {
    return visit.topicId;
  }
  return startingTopic(overview)?.id;
}

TopicSummary? startingTopic(ProgressOverview overview) =>
    overview.core
        .where((t) => overview.of(t.id).status != TopicStatus.completed)
        .firstOrNull ??
    overview.core.firstOrNull;

/// Today tab (plan.md §11): what to do now.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(progressOverviewProvider);
    final visit = ref.watch(lastVisitProvider).value;
    final now = ref.watch(clockProvider).now();
    final compact = LayoutSize.fromContext(context) == LayoutSize.compact;
    final pad = contentPadding(context);

    final List<Widget> slivers = switch (overview) {
      AsyncData(:final value) => [
        SliverPadding(
          padding: pad.copyWith(top: AppSpace.md),
          sliver: SliverList.list(
            children: [
              _ContinueCard(overview: value, visit: visit),
              const SizedBox(height: AppSpace.md),
              _ProgressCard(overview: value),
              const SizedBox(height: AppSpace.md),
              _UpNextCard(
                overview: value,
                excludeTopicId: primaryTopicId(value, visit),
              ),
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
              onPressed: () => ref.invalidate(progressOverviewProvider),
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

class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap, this.semanticLabel});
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

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.icon});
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
        Text(
          text.toUpperCase(),
          style: context.text.footnote.copyWith(
            color: c.secondaryLabel,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.overview, required this.visit});
  final ProgressOverview overview;
  final TopicVisitRow? visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.text;
    TopicSummary? topic;
    String? sectionId;
    if (visit != null) {
      topic = overview.topics.where((x) => x.id == visit!.topicId).firstOrNull;
      sectionId = visit!.sectionId;
    }
    final starting = topic == null;
    topic ??= startingTopic(overview);
    if (topic == null) return const SizedBox.shrink();
    final p = overview.of(topic.id);
    final detail = sectionId == null
        ? null
        : ref.watch(topicDetailProvider(topic.id)).value;
    final section = detail?.sections
        .where((s) => s.id == sectionId)
        .firstOrNull;
    final sectionTitle = section == null || section.level == 0
        ? null
        : displaySectionTitle(section.title);
    final label = starting ? 'Start learning' : 'Continue reading';
    return _Card(
      onTap: () =>
          goToTopic(context, topic!.id, sectionId: starting ? null : sectionId),
      semanticLabel:
          '$label: ${topic.title}${sectionTitle == null ? '' : ', $sectionTitle'}, ${p.percent} percent',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow(label, icon: CupertinoIcons.book),
                const SizedBox(height: 8),
                Text(topic.title, style: t.title3),
                if (sectionTitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sectionTitle,
                    style: t.subheadline.copyWith(color: c.secondaryLabel),
                  ),
                ],
                if (starting) ...[
                  const SizedBox(height: 2),
                  Text(
                    topic.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.subheadline.copyWith(color: c.secondaryLabel),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          ProgressRing(
            value: p.value,
            size: 44,
            stroke: 5,
            child: Text(
              '${p.percent}%',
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.overview});
  final ProgressOverview overview;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final pct = (overview.overall * 100).floor();
    final core = overview.core.length;
    return _Card(
      semanticLabel:
          'Overall progress $pct percent. ${overview.coreCompleted} of $core topics complete. ${overview.readCount} sections read.',
      child: Row(
        children: [
          ProgressRing(
            value: overview.overall,
            size: 64,
            stroke: 7,
            child: Text('$pct%', style: t.headline),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Eyebrow('Your progress', icon: CupertinoIcons.chart_bar),
                const SizedBox(height: 8),
                Text(
                  '${overview.coreCompleted} of $core topics complete',
                  style: t.headline,
                ),
                const SizedBox(height: 2),
                Text(
                  '${plural(overview.readCount, 'section')} read. Progress counts lessons you have actually read.',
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
  const _UpNextCard({required this.overview, this.excludeTopicId});
  final ProgressOverview overview;
  final String? excludeTopicId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final next = overview.core
        .where(
          (x) =>
              x.id != excludeTopicId &&
              overview.of(x.id).status != TopicStatus.completed,
        )
        .firstOrNull;
    if (next == null) {
      return _Card(
        child: Row(
          children: [
            Icon(
              CupertinoIcons.checkmark_seal_fill,
              color: c.success,
              size: 28,
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Text(
                'Every core topic is complete. Nicely done.',
                style: t.headline,
              ),
            ),
          ],
        ),
      );
    }
    return _Card(
      onTap: () => goToTopic(context, next.id),
      semanticLabel: 'Up next: ${next.title}, ${next.estMinutes} minutes',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Eyebrow(
                  'Up next',
                  icon: CupertinoIcons.arrow_right_circle,
                ),
                const SizedBox(height: 8),
                Text(next.title, style: t.title3),
                const SizedBox(height: 2),
                Text(
                  next.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.subheadline.copyWith(color: c.secondaryLabel),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Icon(CupertinoIcons.chevron_right, size: 16, color: c.tertiaryLabel),
        ],
      ),
    );
  }
}
