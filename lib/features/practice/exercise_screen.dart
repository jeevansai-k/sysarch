import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/repositories/practice_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/overlays.dart';
import '../../design/components/pressable.dart';
import '../../design/layout/app_page.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../reader/block_views.dart';

/// A guided design exercise: for each step, write your own answer first,
/// then compare it with the model answer; finish by scoring yourself
/// against the rubric.
class ExerciseScreen extends ConsumerWidget {
  const ExerciseScreen({super.key, required this.moduleId});
  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ex = ref.watch(exerciseProvider(moduleId));
    return switch (ex) {
      AsyncData(value: final e?) => _Exercise(exercise: e),
      AsyncData() => const AppPage(
        title: 'Design exercise',
        largeTitle: false,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: CupertinoIcons.clock,
              title: 'This exercise arrives with the module\'s lessons',
            ),
          ),
        ],
      ),
      AsyncError() => const AppPage(
        title: 'Design exercise',
        largeTitle: false,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: CupertinoIcons.exclamationmark_circle,
              title: 'The exercise could not be loaded',
            ),
          ),
        ],
      ),
      _ => const AppPage(
        title: 'Design exercise',
        largeTitle: false,
        slivers: [SliverFillRemaining(child: Center(child: AppSpinner()))],
      ),
    };
  }
}

class _Exercise extends ConsumerStatefulWidget {
  const _Exercise({required this.exercise});
  final DesignExercise exercise;
  @override
  ConsumerState<_Exercise> createState() => _ExerciseState();
}

class _ExerciseState extends ConsumerState<_Exercise> {
  late final PracticeRepository _repo = ref.read(practiceRepositoryProvider);
  final _controllers = <String, TextEditingController>{};
  ExerciseState _state = ExerciseState.empty;
  bool _loaded = false;
  Timer? _debounce;

  DesignExercise get ex => widget.exercise;

  @override
  void initState() {
    super.initState();
    _repo.exercise(ex.id).then((s) {
      if (!mounted) return;
      setState(() {
        _state = s;
        _loaded = true;
        for (final step in ex.steps) {
          _controllers[step.id] = TextEditingController(
            text: s.notes[step.id] ?? '',
          )..addListener(_scheduleSave);
        }
      });
    });
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _saveNotes);
  }

  ExerciseState _withNotes() => ExerciseState(
    status: _state.status == 'not_started' ? 'in_progress' : _state.status,
    notes: {
      for (final MapEntry(:key, :value) in _controllers.entries)
        if (value.text.trim().isNotEmpty) key: value.text,
    },
    revealed: _state.revealed,
    rubric: _state.rubric,
  );

  void _saveNotes() {
    if (!_loaded) return;
    _state = _withNotes();
    unawaited(_repo.saveExercise(ex.id, _state));
  }

  void _update(ExerciseState Function(ExerciseState) change) {
    final wasDone = _state.completed;
    setState(() => _state = change(_withNotes()));
    unawaited(_repo.saveExercise(ex.id, _state));
    if (_state.completed && !wasDone) {
      unawaited(trackEvent(ref, 'exercise_completed', {'exercise': ex.id}));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _saveNotes();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final pad = contentPadding(context, maxWidth: 720);
    if (!_loaded) {
      return const AppPage(
        title: 'Design exercise',
        largeTitle: false,
        slivers: [SliverFillRemaining(child: Center(child: AppSpinner()))],
      );
    }
    final children = <Widget>[
      Text(
        'DESIGN EXERCISE',
        style: t.footnote.copyWith(
          color: c.secondaryLabel,
          fontWeight: FontWeight.w600,
        ),
      ),
      Semantics(header: true, child: Text(ex.title, style: t.title1)),
      const SizedBox(height: AppSpace.md),
      DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surface,
          shape: AppRadii.shape(AppRadii.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: BlockList(blocks: ex.problem, idPrefix: '${ex.id}/problem'),
        ),
      ),
      const SizedBox(height: AppSpace.sm),
      Text(
        'Work each step in your own words before you open the model answer. '
        'Your answers are saved as you type.',
        style: t.footnote.copyWith(color: c.secondaryLabel),
      ),
    ];
    for (final (i, step) in ex.steps.indexed) {
      final shown = _state.revealed.contains(step.id);
      children.addAll([
        const SizedBox(height: AppSpace.xl),
        Semantics(
          header: true,
          child: Text('Step ${i + 1} · ${step.title}', style: t.title3),
        ),
        const SizedBox(height: AppSpace.xs),
        BlockList(blocks: step.prompt, idPrefix: '${step.id}/prompt'),
        const SizedBox(height: AppSpace.sm),
        Semantics(
          label: 'Your answer for step ${i + 1}',
          textField: true,
          child: CupertinoTextField(
            controller: _controllers[step.id],
            minLines: 4,
            maxLines: 14,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            placeholder: 'Your answer…',
            placeholderStyle: t.body.copyWith(color: c.tertiaryLabel),
            style: t.body.copyWith(color: c.label),
            cursorColor: c.tint,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.fill,
              borderRadius: BorderRadius.circular(AppRadii.cell),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        if (!shown)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: 'Show model answer',
              icon: CupertinoIcons.eye,
              style: AppButtonStyle.tinted,
              onPressed: () => _update(
                (s) => ExerciseState(
                  status: s.status,
                  notes: s.notes,
                  revealed: {...s.revealed, step.id},
                  rubric: s.rubric,
                ),
              ),
            ),
          )
        else
          DecoratedBox(
            decoration: ShapeDecoration(
              color: c.successText.withValues(alpha: c.isDark ? 0.14 : 0.07),
              shape: AppRadii.shape(AppRadii.card),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Model answer',
                    style: t.subheadline.copyWith(
                      color: c.successText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  BlockList(blocks: step.model, idPrefix: '${step.id}/model'),
                ],
              ),
            ),
          ),
      ]);
    }
    if (ex.rubric.isNotEmpty) {
      children.addAll([
        const SizedBox(height: AppSpace.xl),
        Semantics(header: true, child: Text('Score yourself', style: t.title3)),
        const SizedBox(height: 4),
        Text(
          'Tick what your design covered.',
          style: t.footnote.copyWith(color: c.secondaryLabel),
        ),
        const SizedBox(height: AppSpace.xs),
        for (final (i, item) in ex.rubric.indexed)
          _RubricRow(
            text: item,
            checked: _state.rubric.contains(i),
            onChanged: (v) => _update(
              (s) => ExerciseState(
                status: s.status,
                notes: s.notes,
                revealed: s.revealed,
                rubric: v ? {...s.rubric, i} : ({...s.rubric}..remove(i)),
              ),
            ),
          ),
        const SizedBox(height: AppSpace.xs),
        Text(
          '${_state.rubric.length} of ${ex.rubric.length} covered',
          style: t.footnote.copyWith(color: c.secondaryLabel),
        ),
      ]);
    }
    children.addAll([
      const SizedBox(height: AppSpace.lg),
      AppButton(
        label: _state.completed ? 'Completed' : 'Mark exercise complete',
        icon: _state.completed
            ? CupertinoIcons.checkmark_circle_fill
            : CupertinoIcons.checkmark_circle,
        style: _state.completed ? AppButtonStyle.tinted : AppButtonStyle.filled,
        expand: true,
        onPressed: () {
          final done = !_state.completed;
          _update(
            (s) => ExerciseState(
              status: done ? 'completed' : 'in_progress',
              notes: s.notes,
              revealed: s.revealed,
              rubric: s.rubric,
            ),
          );
          if (done) {
            showToast(
              context,
              'Exercise complete',
              icon: CupertinoIcons.checkmark_alt,
            );
          }
        },
      ),
      const SizedBox(height: AppSpace.xxl),
    ]);
    return AppPage(
      title: ex.title,
      largeTitle: false,
      fadeInTitle: true,
      maxContentWidth: 720,
      slivers: [
        SliverPadding(
          padding: pad,
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}

class _RubricRow extends StatelessWidget {
  const _RubricRow({
    required this.text,
    required this.checked,
    required this.onChanged,
  });
  final String text;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onPressed: () => onChanged(!checked),
      semanticLabel: text,
      selected: checked,
      excludeSemantics: true,
      minTouchTarget: true,
      borderRadius: AppRadii.cell,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              checked
                  ? CupertinoIcons.checkmark_square_fill
                  : CupertinoIcons.square,
              size: 22,
              color: checked ? c.tint : c.tertiaryLabel,
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Text(
                text,
                style: context.text.body.copyWith(color: c.label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
