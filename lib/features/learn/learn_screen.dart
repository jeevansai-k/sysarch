import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/services/course_progress.dart';
import '../common/link_actions.dart';
import '../common/text_utils.dart';
import '../common/track_icons.dart';
import '../reader/reader_screen.dart';
import 'module_screen.dart';

/// Course tab. Phones and tablets: course outline → module → lesson.
/// Desktop (≥ 1024): outline column + module page or reader side by side.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({
    super.key,
    this.selectedTopicId,
    this.selectedModuleId,
    this.sectionId,
  });
  final String? selectedTopicId;
  final String? selectedModuleId;
  final String? sectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = LayoutSize.fromContext(context) == LayoutSize.expanded;
    if (!expanded) {
      if (selectedTopicId != null) {
        return ReaderScreen(
          topicId: selectedTopicId!,
          initialSectionId: sectionId,
        );
      }
      if (selectedModuleId != null) {
        return ModuleScreen(moduleId: selectedModuleId!);
      }
      return const _CourseList(selectedModuleId: null, compact: false);
    }
    final c = context.colors;
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    var moduleId = selectedModuleId;
    if (moduleId == null && selectedTopicId != null) {
      moduleId = ref
          .watch(courseProvider)
          .value
          ?.moduleOfLesson(selectedTopicId!)
          ?.id;
    }
    final Widget detail;
    if (selectedTopicId != null) {
      detail = ReaderScreen(
        key: ValueKey('reader-$selectedTopicId-$sectionId'),
        topicId: selectedTopicId!,
        initialSectionId: sectionId,
        embedded: true,
      );
    } else if (selectedModuleId != null) {
      detail = ModuleScreen(
        key: ValueKey('module-$selectedModuleId'),
        moduleId: selectedModuleId!,
        embedded: true,
      );
    } else {
      detail = ColoredBox(
        color: c.background,
        child: const EmptyState(
          icon: CupertinoIcons.book,
          title: 'Choose a module',
          message: 'Pick a module on the left to see its lessons.',
        ),
      );
    }
    return Row(
      children: [
        SizedBox(
          width: 340,
          child: SizedPane(
            child: _CourseList(selectedModuleId: moduleId, compact: true),
          ),
        ),
        SizedBox(
          width: hairline,
          child: ColoredBox(color: c.separator),
        ),
        Expanded(child: SizedPane(child: detail)),
      ],
    );
  }
}

/// Remembers the outline's scroll offset, so choosing a module in the
/// desktop split view (a new page) keeps the list where it was.
class LearnScrollMemory {
  double offset = 0;
}

final learnScrollMemoryProvider = Provider<LearnScrollMemory>(
  (ref) => LearnScrollMemory(),
);

class _CourseList extends ConsumerStatefulWidget {
  const _CourseList({required this.selectedModuleId, required this.compact});
  final String? selectedModuleId;
  final bool compact;

  @override
  ConsumerState<_CourseList> createState() => _CourseListState();
}

class _CourseListState extends ConsumerState<_CourseList> {
  late final LearnScrollMemory _memory = ref.read(learnScrollMemoryProvider);
  late final ScrollController _scroll =
      ScrollController(initialScrollOffset: _memory.offset)..addListener(() {
        if (_scroll.hasClients && _scroll.positions.length == 1) {
          _memory.offset = _scroll.offset;
        }
      });

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseProvider);
    final c = context.colors;
    final t = context.text;
    final compact = widget.compact;
    final maxWidth = compact ? 340.0 : 720.0;

    List<Widget> slivers;
    if (course is AsyncError) {
      slivers = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: CupertinoIcons.exclamationmark_circle,
            title: 'The course could not be loaded',
            action: AppButton(
              label: 'Try again',
              style: AppButtonStyle.tinted,
              onPressed: () => ref.invalidate(courseProvider),
            ),
          ),
        ),
      ];
    } else if (course.value == null) {
      slivers = [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: AppSpinner()),
        ),
      ];
    } else {
      final o = course.value!;
      final pad = contentPadding(context, maxWidth: maxWidth);
      final side = EdgeInsets.only(
        left: compact ? 12 : pad.left,
        right: compact ? 12 : pad.right,
      );
      slivers = [
        SliverPadding(
          padding: side,
          sliver: SliverToBoxAdapter(child: _CourseHeader(course: o)),
        ),
        for (final part in o.parts)
          SliverPadding(
            padding: side,
            sliver: SliverToBoxAdapter(
              child: _PartSection(
                course: o,
                part: part,
                selectedModuleId: widget.selectedModuleId,
              ),
            ),
          ),
        SliverPadding(
          padding: side,
          sliver: SliverToBoxAdapter(
            child: InsetSection(
              header: 'Course tools',
              separatorInset: 58,
              children: [
                ListRow(
                  title: 'Saved lessons',
                  subtitle: 'Lessons you bookmarked',
                  leading: TintedIcon(
                    icon: CupertinoIcons.bookmark,
                    color: c.tint,
                  ),
                  onTap: () => context.push('/saved'),
                ),
                ListRow(
                  title: 'Book coverage',
                  subtitle: 'How much of each book you have studied',
                  leading: TintedIcon(icon: CupertinoIcons.book, color: c.tint),
                  onTap: () => context.push('/learn/coverage'),
                ),
                ListRow(
                  title: 'Final exam',
                  subtitle: 'Mixed questions from the whole course',
                  leading: TintedIcon(
                    icon: CupertinoIcons.rosette,
                    color: c.trackTint('yellow'),
                  ),
                  onTap: () => context.push('/learn/exam/final'),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              (compact ? 12 : pad.left) + 16,
              AppSpace.md,
              (compact ? 12 : pad.right) + 16,
              AppSpace.xl,
            ),
            child: Text(
              'Original Sysarch course. Recommended reading: Designing '
              'Data-Intensive Applications, System Design Interview Vol. 1 '
              'and 2, and Software Engineering at Google.',
              style: t.footnote.copyWith(color: c.secondaryLabel),
            ),
          ),
        ),
      ];
    }
    return AppPage(
      title: 'Course',
      controller: _scroll,
      showBack: false,
      actions: [
        AppIconButton(
          icon: CupertinoIcons.search,
          label: 'Search',
          onPressed: () => context.push('/search'),
        ),
      ],
      maxContentWidth: maxWidth,
      slivers: slivers,
    );
  }
}

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({required this.course});
  final CourseOverview course;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final pct = (course.overall * 100).floor();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm, top: AppSpace.xs),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surface,
          shape: AppRadii.shape(AppRadii.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Row(
            children: [
              ProgressRing(value: course.overall, size: 52, stroke: 5),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'System design, complete',
                      style: t.headline.copyWith(color: c.label),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$pct% · ${course.lessonsDone} of '
                      '${plural(course.lessons.length, 'lesson')} finished',
                      style: t.subheadline.copyWith(color: c.secondaryLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartSection extends StatelessWidget {
  const _PartSection({
    required this.course,
    required this.part,
    required this.selectedModuleId,
  });
  final CourseOverview course;
  final Track part;
  final String? selectedModuleId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final modules = course.modulesOf(part.id).toList();
    final (:done, :total) = course.partLessons(part.id);
    final rows = <Widget>[
      for (final m in modules)
        _ModuleRow(
          course: course,
          module: m,
          part: part,
          selected: m.id == selectedModuleId,
        ),
      if (modules.length > 1 && part.code != '0' && part.code != '8')
        ListRow(
          title: 'Part ${part.code} exam',
          subtitle: 'Mixed questions from every module',
          leading: TintedIcon(
            icon: CupertinoIcons.checkmark_seal,
            color: c.trackTint(part.tint),
          ),
          trailing: _ScoreBadge(best: course.quizBest['exam-${part.id}']),
          onTap: () => context.push('/learn/exam/${part.id}'),
        ),
    ];
    return InsetSection(
      header: 'Part ${part.code} · ${part.title} · $done/$total',
      separatorInset: 58,
      children: rows,
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.course,
    required this.module,
    required this.part,
    required this.selected,
  });
  final CourseOverview course;
  final CourseModule module;
  final Track part;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = course.moduleProgress(module);
    final done = p.status == CourseStatus.completed;
    final soon = p.lessonsAvailable == 0;
    final subtitle = soon
        ? '${plural(p.lessonsTotal, 'lesson')} · in preparation'
        : '${p.lessonsDone} of ${plural(p.lessonsTotal, 'lesson')}'
              '${module.hasExercise ? ' · design exercise' : ''}';
    return ListRow(
      title: '${module.code}  ${module.title}',
      subtitle: subtitle,
      selected: selected,
      semanticLabel:
          'Module ${module.code}, ${module.title}, $subtitle'
          '${done ? ', completed' : ''}',
      leading: TintedIcon(
        icon: trackIcon(part.icon),
        color: soon ? c.tertiaryLabel : c.trackTint(part.tint),
      ),
      trailing: done
          ? Icon(
              CupertinoIcons.checkmark_circle_fill,
              size: 22,
              color: c.success,
            )
          : soon
          ? null
          : ProgressRing(value: p.value, size: 22, stroke: 3),
      onTap: () => goToModule(context, module.id),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.best});
  final double? best;
  @override
  Widget build(BuildContext context) {
    final b = best;
    if (b == null) return const SizedBox.shrink();
    final c = context.colors;
    final pass = b >= ModuleProgress.quizPass;
    return Text(
      '${(b * 100).round()}%',
      style: context.text.footnote.copyWith(
        color: pass ? c.successText : c.secondaryLabel,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
