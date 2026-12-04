import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design/components/pressable.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/note.dart';
import 'highlights.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Today", "Yesterday", "3 Dec" or "3 Dec 2025".
String formatNoteDate(DateTime when, DateTime now) {
  final d = DateTime(when.year, when.month, when.day);
  final today = DateTime(now.year, now.month, now.day);
  final days = today.difference(d).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  final base = '${when.day} ${_months[when.month - 1]}';
  return when.year == now.year ? base : '$base ${when.year}';
}

IconData noteKindIcon(NoteKind kind) => switch (kind) {
  NoteKind.highlight => CupertinoIcons.pencil_outline,
  NoteKind.note => CupertinoIcons.text_bubble,
  NoteKind.figure => CupertinoIcons.photo,
};

String noteKindLabel(NoteKind kind) => switch (kind) {
  NoteKind.highlight => 'Highlight',
  NoteKind.note => 'Note',
  NoteKind.figure => 'Figure',
};

/// Highlighted or quoted lesson text with a colored edge.
class NoteQuote extends StatelessWidget {
  const NoteQuote({
    super.key,
    required this.text,
    required this.color,
    this.maxLines,
  });
  final String text;
  final HighlightColor color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 4,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: highlightSwatch(color),
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
              style: context.text.callout.copyWith(color: c.label, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// A picture saved into a note (read from the note-media folder).
class NoteImage extends ConsumerWidget {
  const NoteImage({
    super.key,
    required this.note,
    this.maxHeight = 220,
    this.cacheWidth,
  });
  final Note note;
  final double maxHeight;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final path = note.imagePath;
    if (path == null) return const SizedBox.shrink();
    final File file = ref.watch(notesRepositoryProvider).imageFile(path);
    final aspect = (note.imageAspect ?? 4 / 3).clamp(0.4, 4.0);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: AspectRatio(
        aspectRatio: aspect,
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(AppRadii.cell),
          child: ColoredBox(
            // Lesson diagrams are drawn on white.
            color: const Color(0xFFFFFFFF),
            child: Image.file(
              file,
              fit: BoxFit.contain,
              cacheWidth: cacheWidth,
              semanticLabel: note.imageCaption ?? 'Saved figure',
              errorBuilder: (_, _, _) => ColoredBox(
                color: c.fill,
                child: Center(
                  child: Icon(CupertinoIcons.photo, color: c.secondaryLabel),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One note in a list. In recall mode the content stays blurred until the
/// learner taps it, so the lesson name works as a prompt.
class NoteCard extends StatefulWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onOpen,
    this.contextLabel,
    this.recall = false,
  });
  final Note note;
  final VoidCallback onOpen;

  /// Lesson title (omitted inside a lesson's own notes list).
  final String? contextLabel;
  final bool recall;

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  bool _revealed = false;

  @override
  void didUpdateWidget(NoteCard old) {
    super.didUpdateWidget(old);
    if (old.recall != widget.recall) _revealed = false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final n = widget.note;
    final hidden = widget.recall && !_revealed;
    final date = formatNoteDate(n.updatedAt, DateTime.now());

    final header = Row(
      children: [
        Icon(noteKindIcon(n.kind), size: 15, color: c.secondaryLabel),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            widget.contextLabel ?? noteKindLabel(n.kind),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.footnote.copyWith(
              color: c.secondaryLabel,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        Text(date, style: t.footnote.copyWith(color: c.tertiaryLabel)),
      ],
    );

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (n.hasQuote) ...[
          const SizedBox(height: AppSpace.sm),
          NoteQuote(text: n.quote!, color: n.color, maxLines: 8),
        ],
        if (n.hasImage) ...[
          const SizedBox(height: AppSpace.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NoteImage(note: n, maxHeight: 180, cacheWidth: 900),
          ),
          if ((n.imageCaption ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              n.imageCaption!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.footnote.copyWith(color: c.secondaryLabel),
            ),
          ],
        ],
        if (n.hasBody) ...[
          const SizedBox(height: AppSpace.sm),
          Text(
            n.body,
            maxLines: 10,
            overflow: TextOverflow.ellipsis,
            style: t.body.copyWith(color: c.label),
          ),
        ],
        if (!n.hasQuote && !n.hasImage && !n.hasBody) ...[
          const SizedBox(height: AppSpace.sm),
          Text('Empty note', style: t.body.copyWith(color: c.tertiaryLabel)),
        ],
      ],
    );

    if (hidden) {
      content = Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
              child: content,
            ),
          ),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: c.popoverFill,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.eye, size: 15, color: c.tint),
                  const SizedBox(width: 6),
                  Text(
                    'Recall, then tap to reveal',
                    style: t.footnote.copyWith(
                      color: c.tint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final semantic = hidden
        ? '${noteKindLabel(n.kind)} from ${widget.contextLabel ?? 'this lesson'}, hidden'
        : [
            '${noteKindLabel(n.kind)}${widget.contextLabel == null ? '' : ' in ${widget.contextLabel}'}, $date',
            if (n.hasQuote) n.quote!,
            if (n.hasImage) 'Figure: ${n.imageCaption ?? ''}',
            if (n.hasBody) 'Note: ${n.body}',
          ].join('. ');

    return Pressable(
      onPressed: hidden
          ? () => setState(() => _revealed = true)
          : widget.onOpen,
      semanticLabel: semantic,
      semanticHint: hidden ? 'Double tap to reveal' : 'Double tap to edit',
      excludeSemantics: true,
      pressedScale: 0.985,
      borderRadius: AppRadii.card,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surface,
          shape: AppRadii.shape(AppRadii.card),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            12,
            AppSpace.md,
            AppSpace.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, content],
          ),
        ),
      ),
    );
  }
}
