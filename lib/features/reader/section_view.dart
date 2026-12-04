import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design/components/pressable.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/content.dart';
import '../common/text_utils.dart';
import '../notes/highlights.dart';
import 'block_views.dart';

/// One section of a lesson. Lesson sections show their heading and text;
/// trade-off sections are a warning callout; further reading collapses.
class SectionView extends StatelessWidget {
  const SectionView({
    super.key,
    required this.section,
    required this.isRead,
    required this.onToggleRead,
    required this.endKey,
  });

  final Section section;
  final bool isRead;
  final VoidCallback onToggleRead;

  /// Marks the end of the section (used to detect "end seen").
  final GlobalKey endKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final s = section;
    final topGap = s.level == 0
        ? 0.0
        : (s.level == 1 ? AppSpace.xxl + 4 : AppSpace.xl);

    Widget body;
    switch (s.kind) {
      case SectionKind.furtherReading:
        body = _FurtherReading(section: s);
      case SectionKind.tradeoffs:
        body = DecoratedBox(
          decoration: ShapeDecoration(
            color: c.warning.withValues(alpha: c.isDark ? 0.16 : 0.10),
            shape: AppRadii.shape(AppRadii.card),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.md,
              14,
              AppSpace.md,
              AppSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.exclamationmark_triangle,
                        size: 18,
                        color: c.warning,
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Expanded(
                        child: Text(
                          displaySectionTitle(s.title),
                          style: t.headline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                BlockList(
                  blocks: s.blocks,
                  idPrefix: s.id,
                  style: t.reading.copyWith(
                    fontSize: (t.reading.fontSize ?? 17) * 0.94,
                  ),
                ),
              ],
            ),
          ),
        );
      case SectionKind.lesson:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.level > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.sm),
                child: Semantics(
                  header: true,
                  child: Text(
                    s.title,
                    style: s.level == 1 ? t.title2 : t.title3,
                  ),
                ),
              ),
            BlockList(blocks: s.blocks, idPrefix: s.id),
          ],
        );
    }

    return SectionScope(
      sectionId: s.id,
      child: Padding(
        padding: EdgeInsets.only(top: topGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            body,
            KeyedSubtree(
              key: endKey,
              child: s.countsForProgress
                  ? Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: ReadToggle(
                          isRead: isRead,
                          onPressed: onToggleRead,
                          sectionTitle: s.level == 0
                              ? 'Overview'
                              : displaySectionTitle(s.title),
                        ),
                      ),
                    )
                  : const SizedBox(height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Mark as read" ↔ "Read" (tap again to undo).
class ReadToggle extends StatelessWidget {
  const ReadToggle({
    super.key,
    required this.isRead,
    required this.onPressed,
    required this.sectionTitle,
  });
  final bool isRead;
  final VoidCallback onPressed;
  final String sectionTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = isRead ? c.successText : c.tint;
    final dur = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: isRead
          ? '$sectionTitle, read'
          : 'Mark $sectionTitle as read',
      semanticHint: isRead ? 'Double tap to mark as unread' : null,
      minTouchTarget: true,
      excludeSemantics: true,
      borderRadius: 100,
      hoverFill: false,
      child: AnimatedContainer(
        duration: dur,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: ShapeDecoration(
          color: color.withValues(alpha: c.isDark ? 0.2 : 0.12),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRead
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.checkmark_circle,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              isRead ? 'Read' : 'Mark as read',
              style: context.text.footnote.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FurtherReading extends StatefulWidget {
  const _FurtherReading({required this.section});
  final Section section;
  @override
  State<_FurtherReading> createState() => _FurtherReadingState();
}

class _FurtherReadingState extends State<_FurtherReading> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final raw = widget.section.title;
    final title = raw.startsWith('Go deeper')
        ? raw
        : raw.contains(':')
        ? 'Further reading: ${raw.split(':').last.trim()}'
        : 'Further reading';
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surface,
        shape: AppRadii.shape(AppRadii.cell),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onPressed: () => setState(() => _open = !_open),
            semanticLabel: title,
            semanticHint: _open
                ? 'Double tap to collapse'
                : 'Double tap to expand',
            excludeSemantics: true,
            pressedScale: 1,
            borderRadius: AppRadii.cell,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Icon(CupertinoIcons.book, size: 18, color: c.secondaryLabel),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(
                    child: Text(
                      title,
                      style: t.subheadline.copyWith(
                        color: c.label,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: context.reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: Icon(
                      CupertinoIcons.chevron_down,
                      size: 15,
                      color: c.tertiaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.md,
                      0,
                      AppSpace.md,
                      AppSpace.md,
                    ),
                    child: BlockList(
                      blocks: widget.section.blocks,
                      idPrefix: widget.section.id,
                      style: t.subheadline,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
