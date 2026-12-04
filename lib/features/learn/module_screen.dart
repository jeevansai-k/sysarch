import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;

import '../../app/providers.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/components/overlays.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/services/course_progress.dart';
import '../common/link_actions.dart';
import '../common/text_utils.dart';
import '../reader/block_views.dart';

/// One module: its lessons in order, the module quiz, the design exercise
/// and a one-page summary.
class ModuleScreen extends ConsumerWidget {
  const ModuleScreen({
    super.key,
    required this.moduleId,
    this.embedded = false,
  });
  final String moduleId;

  /// Shown inside the desktop split view (no back button).
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider).value;
    final module = course?.moduleById[moduleId];
    final c = context.colors;
    final t = context.text;
    if (course == null) {
      return const AppPage(
        title: '',
        largeTitle: false,
        slivers: [SliverFillRemaining(child: Center(child: AppSpinner()))],
      );
    }
    if (module == null) {
      return AppPage(
        title: '',
        largeTitle: false,
        showBack: embedded ? false : null,
        slivers: const [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: CupertinoIcons.book,
              title: 'Module not found',
            ),
          ),
        ],
      );
    }
    final part = course.parts.firstWhere((p) => p.id == module.trackId);
    final p = course.moduleProgress(module);
    final lessons = course.lessonsOf(module);
    final pad = contentPadding(context, maxWidth: 720);
    final best = p.quizBest;

    final header = Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PART ${part.code} · ${part.title.toUpperCase()}',
            style: t.footnote.copyWith(
              color: c.secondaryLabel,
              fontWeight: FontWeight.w600,
            ),
          ),
          Semantics(
            header: true,
            child: Text('${module.code}  ${module.title}', style: t.title1),
          ),
          const SizedBox(height: 6),
          Text(
            '${p.lessonsDone} of ${plural(p.lessonsTotal, 'lesson')} finished'
            '${p.status == CourseStatus.completed ? ' · module complete' : ''}',
            style: t.subheadline.copyWith(color: c.secondaryLabel),
          ),
          if (module.refs != null) ...[
            const SizedBox(height: AppSpace.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(CupertinoIcons.book, size: 16, color: c.secondaryLabel),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Read with: ${module.refs}',
                    style: t.footnote.copyWith(color: c.secondaryLabel),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    final lessonRows = <Widget>[
      for (final l in lessons) _LessonRow(lesson: l, course: course),
    ];

    final practice = <Widget>[
      if (module.hasQuiz)
        ListRow(
          title: 'Module quiz',
          subtitle:
              '${plural(module.quizSize, 'question')} · pass at '
              '${(ModuleProgress.quizPass * 100).round()}%'
              '${best == null ? '' : ' · best ${(best * 100).round()}%'}',
          leading: TintedIcon(
            icon: CupertinoIcons.checkmark_square,
            color: p.quizPassed ? c.success : c.tint,
          ),
          onTap: () => context.push('/learn/module/${module.id}/quiz'),
        ),
      if (module.hasExercise)
        ListRow(
          title: 'Design exercise',
          subtitle: p.exerciseDone
              ? 'Completed'
              : 'Clarify, estimate, design, go deep',
          leading: TintedIcon(
            icon: CupertinoIcons.square_pencil,
            color: p.exerciseDone ? c.success : c.trackTint('orange'),
          ),
          onTap: () => context.push('/learn/module/${module.id}/exercise'),
        ),
    ];

    return AppPage(
      title: module.title,
      largeTitle: false,
      fadeInTitle: true,
      showBack: embedded ? false : null,
      maxContentWidth: 720,
      slivers: [
        SliverPadding(
          padding: pad,
          sliver: SliverList.list(
            children: [
              header,
              InsetSection(
                header: 'Lessons',
                separatorInset: 52,
                children: lessonRows,
              ),
              if (practice.isNotEmpty)
                InsetSection(
                  header: 'Practice',
                  separatorInset: 58,
                  children: practice,
                ),
              if (module.summary.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    AppSpace.lg,
                    16,
                    AppSpace.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Module summary',
                            style: t.footnote.copyWith(
                              color: c.secondaryLabel,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      AppButton(
                        label: 'Save to Notes',
                        icon: CupertinoIcons.square_pencil,
                        style: AppButtonStyle.plain,
                        onPressed: () async {
                          await ref
                              .read(notesRepositoryProvider)
                              .addNote(
                                topicId: module.lessonIds.firstOrNull,
                                quote: module.summary
                                    .map((b) => b.plainText)
                                    .join('\n'),
                                body:
                                    'Summary of ${module.code} ${module.title}',
                              );
                          if (context.mounted) {
                            showToast(
                              context,
                              'Summary saved to Notes',
                              icon: CupertinoIcons.checkmark_alt,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.surface,
                    shape: AppRadii.shape(AppRadii.card),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.md),
                    child: SelectionArea(
                      child: BlockList(
                        blocks: module.summary,
                        idPrefix: 'summary-${module.id}',
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.xxl),
            ],
          ),
        ),
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.course});
  final TopicSummary lesson;
  final CourseOverview course;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = course.lessonDone(lesson.id);
    final value = course.lessonValue(lesson.id);
    final soon = !lesson.available;
    final subtitle = soon
        ? 'In preparation'
        : [
            '${lesson.estMinutes} min',
            if (lesson.isCore) 'interview track',
          ].join(' · ');
    return ListRow(
      title: '${lesson.code}  ${lesson.title}',
      subtitle: subtitle,
      semanticLabel:
          'Lesson ${lesson.code}, ${lesson.title}, $subtitle'
          '${done ? ', finished' : ''}',
      leading: SizedBox(
        width: 28,
        child: Center(
          child: done
              ? Icon(
                  CupertinoIcons.checkmark_circle_fill,
                  size: 22,
                  color: c.success,
                )
              : soon
              ? Icon(CupertinoIcons.clock, size: 20, color: c.tertiaryLabel)
              : ProgressRing(value: value, size: 20, stroke: 3),
        ),
      ),
      onTap: soon
          ? () => showToast(
              context,
              'This lesson is still being written',
              icon: CupertinoIcons.clock,
            )
          : () => goToTopic(context, lesson.id),
    );
  }
}
