import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design/components/controls.dart';
import '../../design/components/grouped_list.dart';
import '../../design/components/pressable.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../../domain/services/course_progress.dart';
import '../common/link_actions.dart';
import '../reader/block_views.dart';

/// What a quiz screen tests: one module, one part (exam) or everything.
sealed class QuizScope {
  const QuizScope();
  String get key;
  String get title;
}

class ModuleQuiz extends QuizScope {
  const ModuleQuiz(this.moduleId);
  final String moduleId;
  @override
  bool operator ==(Object other) =>
      other is ModuleQuiz && other.moduleId == moduleId;
  @override
  int get hashCode => moduleId.hashCode;
  @override
  String get key => moduleId;
  @override
  String get title => 'Module quiz';
}

class PartExam extends QuizScope {
  const PartExam(this.partId);

  /// A part ID, or `final` for the whole course.
  final String partId;
  @override
  bool operator ==(Object other) => other is PartExam && other.partId == partId;
  @override
  int get hashCode => Object.hash('exam', partId);
  bool get isFinal => partId == 'final';
  @override
  String get key => 'exam-$partId';
  @override
  String get title => isFinal ? 'Final exam' : 'Part exam';

  /// Questions drawn per exam.
  int get size => isFinal ? 40 : 25;
}

/// Loads the questions for a scope. Exams draw a mixed sample from all of
/// their modules' quizzes so you must recall which idea applies.
final quizQuestionsProvider =
    FutureProvider.family<List<QuizQuestion>, QuizScope>((ref, scope) async {
      switch (scope) {
        case ModuleQuiz(:final moduleId):
          return ref.watch(moduleQuizProvider(moduleId).future);
        case PartExam(:final partId, :final isFinal):
          final modules = await ref.watch(modulesProvider.future);
          final ids = [
            for (final m in modules)
              if (isFinal || m.trackId == partId) m.id,
          ];
          final all = await ref
              .watch(contentRepositoryProvider)
              .quizQuestions(ids);
          final rnd = math.Random(DateTime.now().millisecondsSinceEpoch);
          final picked = ([...all]..shuffle(rnd)).take(scope.size).toList();
          // Keep course order so the exam flows from early to late topics.
          final pos = {for (var i = 0; i < all.length; i++) all[i].id: i};
          return picked..sort((a, b) => pos[a.id]!.compareTo(pos[b.id]!));
      }
    });

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.scope});
  final QuizScope scope;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final _answers = <String, int>{};
  final _started = DateTime.now();
  int _index = 0;
  bool _finished = false;
  bool _saved = false;

  void _pick(QuizQuestion q, int i) {
    if (_answers.containsKey(q.id)) return;
    setState(() => _answers[q.id] = i);
    HapticFeedback.selectionClick();
    SemanticsService.sendAnnouncement(
      View.of(context),
      i == q.answer ? 'Correct' : 'Incorrect',
      Directionality.of(context),
    );
  }

  Future<void> _finish(List<QuizQuestion> qs) async {
    setState(() => _finished = true);
    if (_saved) return;
    _saved = true;
    final right = qs.where((q) => _answers[q.id] == q.answer).length;
    await ref
        .read(practiceRepositoryProvider)
        .saveAttempt(
          key: widget.scope.key,
          startedAt: _started,
          score: qs.isEmpty ? 0 : right / qs.length,
          answers: _answers,
        );
    await trackEvent(ref, 'quiz_completed', {
      'quiz': widget.scope.key,
      // Rounded to the nearest 10% so a score is never exact.
      'score': qs.isEmpty ? 0 : (right * 10 / qs.length).round() * 10,
    });
  }

  void _restart() {
    ref.invalidate(quizQuestionsProvider(widget.scope));
    setState(() {
      _answers.clear();
      _index = 0;
      _finished = false;
      _saved = false;
    });
  }

  String _title(CourseOverview? course) {
    final s = widget.scope;
    return switch (s) {
      ModuleQuiz(:final moduleId) => () {
        final m = course?.moduleById[moduleId];
        return m == null ? 'Module quiz' : 'Quiz: ${m.code} ${m.title}';
      }(),
      PartExam(:final partId, :final isFinal) =>
        isFinal
            ? 'Final exam'
            : 'Part ${course?.parts.where((p) => p.id == partId).firstOrNull?.code ?? ''} exam',
    };
  }

  @override
  Widget build(BuildContext context) {
    final questions = ref.watch(quizQuestionsProvider(widget.scope));
    final course = ref.watch(courseProvider).value;
    final title = _title(course);
    final pad = contentPadding(context, maxWidth: 680);
    final Widget body = switch (questions) {
      AsyncData(value: final qs) when qs.isEmpty => const EmptyState(
        icon: CupertinoIcons.clock,
        title: 'No questions yet',
        message: 'This quiz arrives with the module\'s lessons.',
      ),
      AsyncData(value: final qs) =>
        _finished
            ? _Results(
                questions: qs,
                answers: _answers,
                course: course,
                onRetry: _restart,
              )
            : _QuestionView(
                key: ValueKey(qs[_index].id),
                question: qs[_index],
                index: _index,
                total: qs.length,
                picked: _answers[qs[_index].id],
                onPick: (i) => _pick(qs[_index], i),
                onNext: () {
                  if (_index + 1 >= qs.length) {
                    _finish(qs);
                  } else {
                    setState(() => _index++);
                  }
                },
              ),
      AsyncError() => const EmptyState(
        icon: CupertinoIcons.exclamationmark_circle,
        title: 'The quiz could not be loaded',
      ),
      _ => const Center(child: AppSpinner()),
    };
    return AppPage(
      title: title,
      largeTitle: false,
      maxContentWidth: 680,
      slivers: [
        SliverPadding(
          padding: pad,
          sliver: SliverToBoxAdapter(child: body),
        ),
      ],
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    super.key,
    required this.question,
    required this.index,
    required this.total,
    required this.picked,
    required this.onPick,
    required this.onNext,
  });
  final QuizQuestion question;
  final int index;
  final int total;
  final int? picked;
  final ValueChanged<int> onPick;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final answered = picked != null;
    final q = question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.sm),
        Text(
          'Question ${index + 1} of $total',
          style: t.footnote.copyWith(
            color: c.secondaryLabel,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            child: LinearProgress(value: (index + 1) / total),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Semantics(
          header: true,
          child: BlockList(
            blocks: q.prompt,
            idPrefix: 'q-${q.id}',
            style: t.title3.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: _Option(
              label: String.fromCharCode(65 + i),
              text: q.options[i],
              state: !answered
                  ? _OptionState.idle
                  : i == q.answer
                  ? _OptionState.correct
                  : i == picked
                  ? _OptionState.wrong
                  : _OptionState.dim,
              onTap: answered ? null : () => onPick(i),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: AppSpace.sm),
          Text(
            picked == q.answer ? 'Correct.' : 'Not quite.',
            style: t.headline.copyWith(
              color: picked == q.answer ? c.successText : c.danger,
            ),
          ),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            BlockList(blocks: q.explanation, idPrefix: 'why-${q.id}'),
          ],
          const SizedBox(height: AppSpace.md),
          AppButton(
            label: index + 1 >= total ? 'See results' : 'Next question',
            icon: CupertinoIcons.arrow_right,
            expand: true,
            onPressed: onNext,
          ),
        ],
        const SizedBox(height: AppSpace.xxl),
      ],
    );
  }
}

/// A thin determinate progress bar in the tint color.
class LinearProgress extends StatelessWidget {
  const LinearProgress({super.key, required this.value});
  final double value;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: c.fill)),
        FractionallySizedBox(
          widthFactor: value.clamp(0, 1),
          child: ColoredBox(color: c.tint),
        ),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dim }

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });
  final String label;
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final Color? edge = switch (state) {
      _OptionState.correct => c.success,
      _OptionState.wrong => c.danger,
      _ => null,
    };
    final status = switch (state) {
      _OptionState.correct => ', correct answer',
      _OptionState.wrong => ', your answer, incorrect',
      _ => '',
    };
    return Pressable(
      onPressed: onTap,
      semanticLabel: 'Option $label: $text$status',
      excludeSemantics: true,
      minTouchTarget: true,
      borderRadius: AppRadii.cell,
      pressedScale: 0.99,
      child: AnimatedContainer(
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: ShapeDecoration(
          color: edge == null
              ? c.surface
              : edge.withValues(alpha: c.isDark ? 0.22 : 0.12),
          shape: AppRadii.shape(AppRadii.cell).copyWith(
            side: BorderSide(
              color: edge ?? c.separator,
              width: edge == null ? 0.5 : 1.5,
            ),
          ),
        ),
        child: Opacity(
          opacity: state == _OptionState.dim ? 0.6 : 1,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 26,
                child: Text(
                  label,
                  style: t.body.copyWith(
                    color: edge ?? c.secondaryLabel,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(text, style: t.body.copyWith(color: c.label)),
              ),
              if (edge != null)
                Icon(
                  state == _OptionState.correct
                      ? CupertinoIcons.checkmark_circle_fill
                      : CupertinoIcons.xmark_circle_fill,
                  color: edge,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.questions,
    required this.answers,
    required this.course,
    required this.onRetry,
  });
  final List<QuizQuestion> questions;
  final Map<String, int> answers;
  final CourseOverview? course;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final right = questions.where((q) => answers[q.id] == q.answer).length;
    final score = questions.isEmpty ? 0.0 : right / questions.length;
    final pass = score >= ModuleProgress.quizPass;
    final missed = questions.where((q) => answers[q.id] != q.answer).toList();
    // Lessons to revisit: those teaching missed questions, else the module.
    final revisit = <String, String>{};
    for (final q in missed) {
      final lesson = q.lessonId == null
          ? null
          : course?.lessonById[q.lessonId!];
      if (lesson != null) {
        revisit['l:${lesson.id}'] = '${lesson.code}  ${lesson.title}';
      } else {
        final m = course?.moduleById[q.moduleId];
        if (m != null) revisit['m:${m.id}'] = '${m.code}  ${m.title}';
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.lg),
        Center(child: ProgressRing(value: score, size: 96, stroke: 8)),
        const SizedBox(height: AppSpace.md),
        Center(
          child: Text(
            '${(score * 100).round()}%',
            style: t.largeTitle.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Center(
          child: Text(
            '$right of ${questions.length} correct · '
            '${pass ? 'Passed' : 'Pass mark is ${(ModuleProgress.quizPass * 100).round()}%'}',
            style: t.subheadline.copyWith(
              color: pass ? c.successText : c.secondaryLabel,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        if (revisit.isNotEmpty)
          InsetSection(
            header: 'Revisit',
            footer: 'These lessons teach the questions you missed.',
            children: [
              for (final MapEntry(:key, :value) in revisit.entries)
                ListRow(
                  title: value,
                  onTap: () => key.startsWith('l:')
                      ? goToTopic(context, key.substring(2))
                      : goToModule(context, key.substring(2)),
                ),
            ],
          ),
        const SizedBox(height: AppSpace.md),
        AppButton(
          label: 'Try again',
          icon: CupertinoIcons.arrow_counterclockwise,
          style: pass ? AppButtonStyle.tinted : AppButtonStyle.filled,
          expand: true,
          onPressed: onRetry,
        ),
        const SizedBox(height: AppSpace.xxl),
      ],
    );
  }
}
