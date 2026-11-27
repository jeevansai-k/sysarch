import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/services/progress_calculator.dart';
import '../common/link_actions.dart';
import '../common/text_utils.dart';
import '../common/track_icons.dart';
import '../reader/reader_screen.dart';

/// Learn tab. Phones and tablets: a grouped list that pushes the reader.
/// Desktop (≥ 1024): list column + reader side by side.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key, this.selectedTopicId, this.sectionId});
  final String? selectedTopicId;
  final String? sectionId;

  @override
  Widget build(BuildContext context) {
    final expanded = LayoutSize.fromContext(context) == LayoutSize.expanded;
    if (!expanded) {
      if (selectedTopicId != null) {
        return ReaderScreen(
          topicId: selectedTopicId!,
          initialSectionId: sectionId,
        );
      }
      return const _LearnList(selectedId: null, compactHeader: false);
    }
    final c = context.colors;
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    return Row(
      children: [
        SizedBox(
          width: 340,
          child: SizedPane(
            child: _LearnList(selectedId: selectedTopicId, compactHeader: true),
          ),
        ),
        SizedBox(
          width: hairline,
          child: ColoredBox(color: c.separator),
        ),
        Expanded(
          child: SizedPane(
            child: selectedTopicId == null
                ? ColoredBox(
                    color: c.background,
                    child: const EmptyState(
                      icon: CupertinoIcons.book,
                      title: 'Choose a topic',
                      message: 'Pick a lesson on the left to start reading.',
                    ),
                  )
                : ReaderScreen(
                    key: ValueKey('reader-$selectedTopicId-$sectionId'),
                    topicId: selectedTopicId!,
                    initialSectionId: sectionId,
                    embedded: true,
                  ),
          ),
        ),
      ],
    );
  }
}

/// Remembers the Learn list's scroll offset, so choosing a topic in the
/// desktop split view (a new page) keeps the list where it was.
class LearnScrollMemory {
  double offset = 0;
}

final learnScrollMemoryProvider = Provider<LearnScrollMemory>(
  (ref) => LearnScrollMemory(),
);

class _LearnList extends ConsumerStatefulWidget {
  const _LearnList({required this.selectedId, required this.compactHeader});
  final String? selectedId;
  final bool compactHeader;

  @override
  ConsumerState<_LearnList> createState() => _LearnListState();
}

class _LearnListState extends ConsumerState<_LearnList> {
  late final LearnScrollMemory _memory = ref.read(learnScrollMemoryProvider);
  late final ScrollController _scroll =
      ScrollController(initialScrollOffset: _memory.offset)..addListener(() {
        if (_scroll.hasClients && _scroll.positions.length == 1) {
          _memory.offset = _scroll.offset;
        }
      });

  String? get selectedId => widget.selectedId;
  bool get compactHeader => widget.compactHeader;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(tracksProvider);
    final topics = ref.watch(topicsProvider);
    final progress = ref.watch(progressOverviewProvider).value;
    final c = context.colors;

    List<Widget> slivers;
    if (tracks is AsyncError || topics is AsyncError) {
      slivers = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: CupertinoIcons.exclamationmark_circle,
            title: 'Lessons could not be loaded',
            action: AppButton(
              label: 'Try again',
              style: AppButtonStyle.tinted,
              onPressed: () => ref.invalidate(topicsProvider),
            ),
          ),
        ),
      ];
    } else if (tracks.value == null || topics.value == null) {
      slivers = [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: AppSpinner()),
        ),
      ];
    } else {
      final pad = contentPadding(context, maxWidth: compactHeader ? 340 : 720);
      final byTrack = <String, List<TopicSummary>>{};
      for (final t in topics.value!) {
        byTrack.putIfAbsent(t.trackId, () => []).add(t);
      }
      slivers = [
        for (final track in tracks.value!)
          if (byTrack[track.id]?.isNotEmpty ?? false)
            SliverPadding(
              padding: EdgeInsets.only(
                left: compactHeader ? 12 : pad.left,
                right: compactHeader ? 12 : pad.right,
              ),
              sliver: SliverToBoxAdapter(
                child: InsetSection(
                  header: track.title,
                  separatorInset: 58,
                  children: [
                    for (final t in byTrack[track.id]!)
                      _TopicRow(
                        topic: t,
                        track: track,
                        progress: progress?.of(t.id) ?? TopicProgress.empty,
                        selected: t.id == selectedId,
                      ),
                  ],
                ),
              ),
            ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              pad.left + 16,
              AppSpace.lg,
              pad.right + 16,
              0,
            ),
            child: Text(
              'Lessons adapted from The System Design Primer by Donne Martin (CC BY 4.0).',
              style: context.text.footnote.copyWith(color: c.secondaryLabel),
            ),
          ),
        ),
      ];
    }
    return AppPage(
      title: 'Learn',
      controller: _scroll,
      showBack: false,
      maxContentWidth: compactHeader ? 340 : 720,
      slivers: slivers,
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.topic,
    required this.track,
    required this.progress,
    required this.selected,
  });
  final TopicSummary topic;
  final Track track;
  final TopicProgress progress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pct = progress.percent;
    final done = progress.status == TopicStatus.completed;
    final statusWord = switch (progress.status) {
      TopicStatus.completed => 'completed',
      TopicStatus.inProgress => '$pct percent read',
      TopicStatus.notStarted => 'not started',
    };
    return ListRow(
      title: topic.title,
      subtitle:
          '${plural(topic.sectionCount, 'section')} · ${topic.estMinutes} min',
      selected: selected,
      semanticLabel:
          '${topic.title}, ${plural(topic.sectionCount, 'section')}, ${topic.estMinutes} minutes, $statusWord',
      leading: TintedIcon(
        icon: trackIcon(track.icon),
        color: c.trackTint(track.tint),
      ),
      trailing: topic.isCore
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (done)
                  Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    size: 22,
                    color: c.success,
                  )
                else
                  ProgressRing(value: progress.value, size: 22, stroke: 3),
                const SizedBox(width: 6),
                SizedBox(
                  width: 36,
                  child: Text(
                    done ? 'Done' : '$pct%',
                    textAlign: TextAlign.right,
                    style: context.text.footnote.copyWith(
                      color: c.secondaryLabel,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            )
          : null,
      onTap: () => goToTopic(context, topic.id),
    );
  }
}
