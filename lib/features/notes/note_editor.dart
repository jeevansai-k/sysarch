import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;

import '../../app/providers.dart';
import '../../data/repositories/notes_repository.dart';
import '../../design/components/controls.dart';
import '../../design/components/overlays.dart';
import '../../design/components/pressable.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/blocks.dart';
import '../../domain/models/content.dart';
import '../../domain/models/note.dart';
import 'highlights.dart';
import 'note_widgets.dart';

/// Opens the editor for a saved note. [onShowInLesson] is called after the
/// panel closes when the learner asks to see the note in its lesson.
Future<void> showNoteEditor(
  BuildContext context, {
  required Note note,
  bool focusBody = false,
  VoidCallback? onShowInLesson,
}) {
  return showPanel<void>(
    context,
    sideSheet: true,
    title: noteKindLabel(note.kind),
    builder: (_) => NoteEditor(
      noteId: note.id,
      initial: note,
      focusBody: focusBody,
      onShowInLesson: onShowInLesson,
    ),
  );
}

class NoteEditor extends ConsumerStatefulWidget {
  const NoteEditor({
    super.key,
    required this.noteId,
    required this.initial,
    this.focusBody = false,
    this.onShowInLesson,
  });
  final String noteId;
  final Note initial;
  final bool focusBody;
  final VoidCallback? onShowInLesson;

  @override
  ConsumerState<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<NoteEditor> {
  late final NotesRepository _repo = ref.read(notesRepositoryProvider);
  late final _body = TextEditingController(text: widget.initial.body);
  final _focus = FocusNode();
  Timer? _debounce;
  String _savedBody = '';
  bool _deleted = false;
  bool _confirmDelete = false;

  @override
  void initState() {
    super.initState();
    _savedBody = widget.initial.body;
    _body.addListener(_scheduleSave);
    if (widget.focusBody) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _saveBody);
  }

  void _saveBody() {
    if (_deleted || _body.text == _savedBody) return;
    _savedBody = _body.text;
    unawaited(_repo.updateBody(widget.noteId, _body.text));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _saveBody();
    _body.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (!_confirmDelete) {
      setState(() => _confirmDelete = true);
      return;
    }
    _deleted = true;
    await _repo.delete(widget.noteId);
    if (!mounted) return;
    final nav = Navigator.of(context);
    showToast(context, 'Note deleted', icon: CupertinoIcons.trash);
    nav.maybePop();
  }

  Future<void> _addFigure(Note note) async {
    final picked = await pickLessonFigure(context, topicId: note.topicId!);
    if (picked == null || !mounted) return;
    final bytes = await rootBundle.load(picked.image.assetPath);
    await _repo.attachImage(
      note.id,
      bytes: bytes.buffer.asUint8List(),
      extension: picked.image.file.split('.').last,
      caption: picked.figure.caption ?? picked.figure.alt,
      aspect: picked.image.aspectRatio,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final notes = ref.watch(notesProvider).value;
    final note =
        notes?.where((n) => n.id == widget.noteId).firstOrNull ??
        widget.initial;

    final colorRow = Row(
      children: [
        Text('Color', style: t.subheadline.copyWith(color: c.secondaryLabel)),
        const Spacer(),
        for (final hc in HighlightColor.values)
          _Swatch(
            color: hc,
            selected: note.color == hc,
            onTap: () => _repo.updateColor(note.id, hc),
          ),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (note.hasQuote) ...[
            SelectionArea(
              child: NoteQuote(text: note.quote!, color: note.color),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          if (note.hasImage) ...[
            NoteImage(note: note, maxHeight: 300, cacheWidth: 1400),
            if ((note.imageCaption ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                note.imageCaption!,
                style: t.footnote.copyWith(color: c.secondaryLabel),
              ),
            ],
            if (note.kind != NoteKind.figure)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  label: 'Remove figure',
                  icon: CupertinoIcons.minus_circle,
                  style: AppButtonStyle.plain,
                  onPressed: () => _repo.removeImage(note.id),
                ),
              ),
            const SizedBox(height: AppSpace.sm),
          ],
          Semantics(
            label: 'Your note',
            textField: true,
            child: CupertinoTextField(
              controller: _body,
              focusNode: _focus,
              minLines: 4,
              maxLines: 12,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              placeholder:
                  'Write it in your own words. What should you remember?',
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
          const SizedBox(height: 6),
          Text(
            'Saved automatically.',
            style: t.footnote.copyWith(color: c.tertiaryLabel),
          ),
          if (note.hasQuote) ...[const SizedBox(height: AppSpace.md), colorRow],
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xs,
            children: [
              if (note.topicId != null && note.kind != NoteKind.figure)
                AppButton(
                  label: note.hasImage ? 'Change figure' : 'Add figure',
                  icon: CupertinoIcons.photo_on_rectangle,
                  style: AppButtonStyle.tinted,
                  onPressed: () => _addFigure(note),
                ),
              if (widget.onShowInLesson != null && note.topicId != null)
                AppButton(
                  label: 'Show in lesson',
                  icon: CupertinoIcons.book,
                  style: AppButtonStyle.tinted,
                  onPressed: () {
                    _saveBody();
                    Navigator.of(context).maybePop();
                    widget.onShowInLesson!();
                  },
                ),
              _DeleteButton(confirm: _confirmDelete, onPressed: _delete),
            ],
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final HighlightColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onPressed: onTap,
      semanticLabel: '${color.label} highlight',
      selected: selected,
      excludeSemantics: true,
      minTouchTarget: true,
      borderRadius: 100,
      hoverFill: false,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: CircleBorder(
              side: BorderSide(
                color: selected ? c.label : const Color(0x00000000),
                width: 2,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: highlightSwatch(color),
                shape: const CircleBorder(),
              ),
              child: const SizedBox.square(dimension: 24),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.confirm, required this.onPressed});
  final bool confirm;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = confirm ? 'Tap again to delete' : 'Delete';
    return Pressable(
      onPressed: onPressed,
      semanticLabel: confirm ? 'Confirm delete note' : 'Delete note',
      excludeSemantics: true,
      minTouchTarget: true,
      borderRadius: 100,
      hoverFill: false,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.danger.withValues(alpha: confirm ? 0.9 : 0.12),
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.trash,
                size: 16,
                color: confirm ? const Color(0xFFFFFFFF) : c.danger,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.text.subheadline.copyWith(
                  color: confirm ? const Color(0xFFFFFFFF) : c.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every figure in a lesson that has an image, in reading order.
List<({Section section, FigureBlock figure})> figuresOf(TopicDetail topic) {
  final out = <({Section section, FigureBlock figure})>[];
  void walk(Section s, List<ContentBlock> blocks) {
    for (final b in blocks) {
      switch (b) {
        case FigureBlock() when b.imageId != null:
          out.add((section: s, figure: b));
        case ListBlock(:final items):
          for (final item in items) {
            walk(s, item);
          }
        case QuoteBlock(:final blocks):
          walk(s, blocks);
        default:
          break;
      }
    }
  }

  for (final s in topic.sections) {
    walk(s, s.blocks);
  }
  return out;
}

/// Lets the learner pick one of a lesson's figures.
Future<({FigureBlock figure, ImageMeta image})?> pickLessonFigure(
  BuildContext context, {
  required String topicId,
}) {
  return showPanel<({FigureBlock figure, ImageMeta image})>(
    context,
    title: 'Add a figure',
    builder: (_) => _FigurePicker(topicId: topicId),
  );
}

class _FigurePicker extends ConsumerWidget {
  const _FigurePicker({required this.topicId});
  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final topic = ref.watch(topicDetailProvider(topicId)).value;
    final images = ref.watch(imagesProvider).value;
    if (topic == null || images == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpace.xl),
        child: AppSpinner(),
      );
    }
    final figures = [
      for (final f in figuresOf(topic))
        if (images[f.figure.imageId] != null)
          (figure: f.figure, image: images[f.figure.imageId]!),
    ];
    if (figures.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: AppSpace.lg),
        child: EmptyState(
          icon: CupertinoIcons.photo,
          title: 'No figures in this lesson',
        ),
      );
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        0,
        AppSpace.md,
        AppSpace.lg,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: AppSpace.sm,
        crossAxisSpacing: AppSpace.sm,
        childAspectRatio: 1.2,
      ),
      itemCount: figures.length,
      itemBuilder: (context, i) {
        final f = figures[i];
        return Pressable(
          onPressed: () => Navigator.of(context).pop(f),
          semanticLabel: f.figure.alt,
          excludeSemantics: true,
          borderRadius: AppRadii.cell,
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(AppRadii.cell),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                border: Border.all(color: c.separator, width: 0.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Image.asset(
                  f.image.assetPath,
                  fit: BoxFit.contain,
                  cacheWidth: (200 * dpr).round(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
