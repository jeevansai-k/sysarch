import 'dart:async';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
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
import '../reader/course_blocks.dart';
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
    await _repo.attachImage(
      note.id,
      bytes: picked.bytes,
      extension: picked.extension,
      caption: picked.caption,
      aspect: picked.aspect,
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

/// A picture chosen for a note: lesson figure (asset) or diagram (rendered).
typedef PickedImage = ({
  Uint8List bytes,
  String extension,
  String caption,
  double aspect,
});

/// Every diagram in a lesson, in reading order.
List<DiagramBlock> diagramsOf(TopicDetail topic) {
  final out = <DiagramBlock>[];
  void walk(List<ContentBlock> blocks) {
    for (final b in blocks) {
      switch (b) {
        case DiagramBlock():
          out.add(b);
        case ListBlock(:final items):
          items.forEach(walk);
        case QuoteBlock(:final blocks) || CalloutBlock(:final blocks):
          walk(blocks);
        default:
          break;
      }
    }
  }

  for (final s in topic.sections) {
    walk(s.blocks);
  }
  return out;
}

/// Lets the learner pick one of a lesson's figures or diagrams.
Future<PickedImage?> pickLessonFigure(
  BuildContext context, {
  required String topicId,
}) {
  return showPanel<PickedImage>(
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
    final diagrams = diagramsOf(topic);
    if (figures.isEmpty && diagrams.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: AppSpace.lg),
        child: EmptyState(
          icon: CupertinoIcons.photo,
          title: 'No figures in this lesson',
        ),
      );
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final tiles = <Widget>[
      for (final d in diagrams) _DiagramTile(diagram: d),
      for (final f in figures)
        Pressable(
          onPressed: () async {
            final data = await rootBundle.load(f.image.assetPath);
            if (!context.mounted) return;
            Navigator.of(context).pop<PickedImage>((
              bytes: data.buffer.asUint8List(),
              extension: f.image.file.split('.').last,
              caption: f.figure.caption ?? f.figure.alt,
              aspect: f.image.aspectRatio,
            ));
          },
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
        ),
    ];
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        0,
        AppSpace.md,
        AppSpace.lg,
      ),
      children: [
        for (final t in tiles)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: t,
          ),
      ],
    );
  }
}

/// A lesson diagram drawn as a pickable tile; tapping captures it as PNG.
class _DiagramTile extends StatefulWidget {
  const _DiagramTile({required this.diagram});
  final DiagramBlock diagram;
  @override
  State<_DiagramTile> createState() => _DiagramTileState();
}

class _DiagramTileState extends State<_DiagramTile> {
  final _boundary = GlobalKey();

  Future<void> _pick() async {
    final ro = _boundary.currentContext?.findRenderObject();
    if (ro is! RenderRepaintBoundary) return;
    final image = await ro.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final aspect = image.width / image.height;
    image.dispose();
    if (data == null || !mounted) return;
    Navigator.of(context).pop<PickedImage>((
      bytes: data.buffer.asUint8List(),
      extension: 'png',
      caption: widget.diagram.caption ?? widget.diagram.alt,
      aspect: aspect,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onPressed: _pick,
      semanticLabel: 'Diagram: ${widget.diagram.alt}',
      excludeSemantics: true,
      borderRadius: AppRadii.cell,
      pressedScale: 0.99,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surface,
          shape: AppRadii.shape(AppRadii.cell)
              .copyWith(side: BorderSide(color: c.separator, width: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: LayoutBuilder(
            builder: (context, box) => RepaintBoundary(
              key: _boundary,
              child: ColoredBox(
                color: c.surface,
                child: DiagramCanvas(
                  block: widget.diagram,
                  width: box.maxWidth,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
