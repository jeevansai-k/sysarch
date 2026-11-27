import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import '../../design/components/overlays.dart';
import '../../design/components/pressable.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/blocks.dart';
import '../../domain/models/content.dart';

/// Handles taps on links inside content (provided by the reader).
class LinkScope extends InheritedWidget {
  const LinkScope({
    super.key,
    required this.onLink,
    required this.onImage,
    required super.child,
  });
  final void Function(LinkTarget target) onLink;
  final void Function(FigureBlock figure, ImageMeta image, String heroTag)
  onImage;

  static LinkScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LinkScope>();

  @override
  bool updateShouldNotify(LinkScope old) =>
      old.onLink != onLink || old.onImage != onImage;
}

/// Images available to block views.
class ImageScope extends InheritedWidget {
  const ImageScope({super.key, required this.images, required super.child});
  final Map<String, ImageMeta> images;
  static Map<String, ImageMeta> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ImageScope>()?.images ??
      const {};
  @override
  bool updateShouldNotify(ImageScope old) => old.images != images;
}

/// Renders a list of blocks with consistent vertical rhythm.
class BlockList extends StatelessWidget {
  const BlockList({
    super.key,
    required this.blocks,
    required this.idPrefix,
    this.style,
  });
  final List<ContentBlock> blocks;

  /// Unique prefix for hero tags (e.g. the section ID).
  final String idPrefix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      if (i > 0) {
        children.add(
          SizedBox(
            height: blocks[i] is HeadingBlock ? AppSpace.lg : AppSpace.sm,
          ),
        );
      }
      children.add(
        BlockView(block: blocks[i], id: '$idPrefix/$i', style: style),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class BlockView extends StatelessWidget {
  const BlockView({
    super.key,
    required this.block,
    required this.id,
    this.style,
  });
  final ContentBlock block;
  final String id;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final base = style ?? t.reading;
    return switch (block) {
      HeadingBlock(:final level, :final runs) => Semantics(
        header: true,
        child: RichRuns(
          runs: runs,
          style: (level <= 2 ? t.title3 : t.headline).copyWith(fontSize: null),
        ),
      ),
      ParagraphBlock(:final runs) => RichRuns(runs: runs, style: base),
      ListBlock() => _ListView(block: block as ListBlock, id: id, style: base),
      CodeBlock() => CodeView(block: block as CodeBlock),
      TableBlock() => TableView(block: block as TableBlock),
      FigureBlock() => FigureView(
        block: block as FigureBlock,
        heroTag: 'fig/$id',
      ),
      QuoteBlock(:final blocks) => _QuoteView(
        blocks: blocks,
        id: id,
        style: base,
      ),
      RuleBlock() => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        child: SizedBox(
          height: 1 / MediaQuery.devicePixelRatioOf(context),
          child: ColoredBox(color: context.colors.separator),
        ),
      ),
    };
  }
}

/// Rich text runs with tappable links. External links get a ↗ marker.
class RichRuns extends StatefulWidget {
  const RichRuns({
    super.key,
    required this.runs,
    required this.style,
    this.textAlign,
  });
  final List<TextRun> runs;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  State<RichRuns> createState() => _RichRunsState();
}

class _RichRunsState extends State<RichRuns> {
  final _recognizers = <TapGestureRecognizer>[];

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final c = context.colors;
    final scope = LinkScope.of(context);
    final code = context.text.code;
    final spans = <InlineSpan>[];
    for (final r in widget.runs) {
      var s = const TextStyle();
      if (r.strong) s = s.copyWith(fontWeight: FontWeight.w600);
      if (r.em) s = s.copyWith(fontStyle: FontStyle.italic);
      if (r.strike) s = s.copyWith(decoration: TextDecoration.lineThrough);
      if (r.code) {
        s = s.copyWith(
          fontFamily: code.fontFamily,
          fontSize: (widget.style.fontSize ?? 17) * 0.88,
          backgroundColor: c.fill,
        );
      }
      final link = r.link;
      if (link != null && scope != null) {
        final rec = TapGestureRecognizer()..onTap = () => scope.onLink(link);
        _recognizers.add(rec);
        final external = link is UrlLink;
        spans.add(
          TextSpan(
            text: r.text,
            style: s.copyWith(color: c.tint),
            recognizer: rec,
            mouseCursor: SystemMouseCursors.click,
            semanticsLabel: external
                ? '${r.text}, external link'
                : '${r.text}, link',
          ),
        );
        if (external) {
          spans.add(
            TextSpan(
              text: ' ↗',
              style: s.copyWith(
                color: c.tint,
                fontSize: (widget.style.fontSize ?? 17) * 0.8,
              ),
            ),
          );
        }
      } else {
        spans.add(TextSpan(text: r.text, style: s));
      }
    }
    return Text.rich(
      TextSpan(style: widget.style, children: spans),
      textAlign: widget.textAlign,
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.block, required this.id, required this.style});
  final ListBlock block;
  final String id;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = style.fontSize ?? 17;
    final children = <Widget>[];
    for (var i = 0; i < block.items.length; i++) {
      final marker = block.ordered ? '${block.start + i}.' : '•';
      children.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpace.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: size * (block.ordered ? 1.7 : 1.2),
                child: ExcludeSemantics(
                  child: Text(
                    marker,
                    style: style.copyWith(
                      color: block.ordered ? c.secondaryLabel : c.tertiaryLabel,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: BlockList(
                  blocks: block.items[i],
                  idPrefix: '$id/$i',
                  style: style,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _QuoteView extends StatelessWidget {
  const _QuoteView({
    required this.blocks,
    required this.id,
    required this.style,
  });
  final List<ContentBlock> blocks;
  final String id;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 3,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.fillStrong,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: BlockList(
              blocks: blocks,
              idPrefix: id,
              style: style.copyWith(color: c.secondaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// Monospaced code with build-time syntax colors and a Copy button.
class CodeView extends StatelessWidget {
  const CodeView({super.key, required this.block});
  final CodeBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.text.code.copyWith(color: c.label);
    final tokens = block.tokens;
    final text = tokens == null
        ? TextSpan(text: block.code, style: style)
        : TextSpan(
            style: style,
            children: [
              for (final t in tokens)
                TextSpan(
                  text: t.text,
                  style: TextStyle(
                    color: c.codeColor(t.kind),
                    fontStyle: t.kind?.contains('comment') ?? false
                        ? FontStyle.italic
                        : null,
                  ),
                ),
            ],
          );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.codeBackground,
        shape: AppRadii.shape(AppRadii.cell),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    (block.language ?? 'text').toUpperCase(),
                    style: context.text.caption.copyWith(
                      color: c.secondaryLabel,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Pressable(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: block.code));
                    showToast(
                      context,
                      'Code copied',
                      icon: CupertinoIcons.doc_on_doc,
                    );
                  },
                  semanticLabel: 'Copy code',
                  minTouchTarget: true,
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.doc_on_doc,
                          size: 15,
                          color: c.tint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: context.text.footnote.copyWith(color: c.tint),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
            child: Semantics(
              label: 'Code',
              child: Text.rich(text, softWrap: false),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontally scrollable table with a bold header row.
class TableView extends StatelessWidget {
  const TableView({super.key, required this.block});
  final TableBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    final cellStyle = context.text.callout.copyWith(
      fontSize: (context.text.reading.fontSize ?? 17) * 0.88,
    );
    final cols = block.columnCount;
    TextAlign align(int i) =>
        switch (i < block.align.length ? block.align[i] : 'left') {
          'right' => TextAlign.right,
          'center' => TextAlign.center,
          _ => TextAlign.left,
        };
    TableRow row(List<List<TextRun>> cells, {bool header = false}) => TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: c.separator,
            width: header ? hairline * 2 : hairline,
          ),
        ),
      ),
      children: [
        for (var i = 0; i < cols; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: RichRuns(
                runs: i < cells.length ? cells[i] : const [],
                style: header
                    ? cellStyle.copyWith(fontWeight: FontWeight.w600)
                    : cellStyle,
                textAlign: align(i),
              ),
            ),
          ),
      ],
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surface,
        shape: AppRadii.shape(AppRadii.cell),
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(AppRadii.cell),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            children: [
              if (block.header.isNotEmpty) row(block.header, header: true),
              for (final r in block.rows) row(r),
            ],
          ),
        ),
      ),
    );
  }
}

/// Diagram with a color placeholder, caption and source credit. Tapping
/// opens the zoomable viewer (hero transition to and from this spot).
class FigureView extends StatelessWidget {
  const FigureView({super.key, required this.block, required this.heroTag});
  final FigureBlock block;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final meta = block.imageId == null
        ? null
        : ImageScope.of(context)[block.imageId];
    final scope = LinkScope.of(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    Widget picture;
    if (meta == null) {
      picture = DecoratedBox(
        decoration: ShapeDecoration(
          color: c.fill,
          shape: AppRadii.shape(AppRadii.cell)
              .copyWith(side: BorderSide(color: c.separator, width: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Row(
            children: [
              Icon(CupertinoIcons.photo, color: c.secondaryLabel),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  'This diagram is not included offline.',
                  style: t.footnote.copyWith(color: c.secondaryLabel),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      picture = LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth.isFinite ? box.maxWidth : 600.0;
          final cacheWidth = (width * dpr)
              .clamp(64, meta.width.toDouble())
              .round();
          final image = Hero(
            tag: heroTag,
            child: AspectRatio(
              aspectRatio: meta.aspectRatio,
              child: ColoredBox(
                color: Color(meta.avgColor),
                child: Image.asset(
                  meta.assetPath,
                  cacheWidth: cacheWidth,
                  fit: BoxFit.contain,
                  semanticLabel: block.alt,
                  frameBuilder: (context, child, frame, sync) =>
                      sync || frame != null ? child : const SizedBox.expand(),
                  errorBuilder: (context, _, _) => Center(
                    child: Icon(CupertinoIcons.photo, color: c.secondaryLabel),
                  ),
                ),
              ),
            ),
          );
          return Pressable(
            onPressed: scope == null
                ? null
                : () => scope.onImage(block, meta, heroTag),
            semanticLabel: '${block.alt}. Double tap to zoom.',
            excludeSemantics: true,
            hoverFill: false,
            pressedScale: 0.99,
            borderRadius: AppRadii.cell,
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(AppRadii.cell),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: Color(0xFFFFFFFF)),
                child: image,
              ),
            ),
          );
        },
      );
    }

    final hasSource = block.sourceTitle != null || block.sourceUrl != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        picture,
        if (block.caption != null || hasSource)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (block.caption != null)
                  Text(
                    block.caption!,
                    style: t.footnote.copyWith(color: c.secondaryLabel),
                  ),
                if (hasSource)
                  RichRuns(
                    style: t.footnote.copyWith(color: c.secondaryLabel),
                    runs: [
                      const TextRun('Source: '),
                      TextRun(
                        block.sourceTitle ?? block.sourceUrl!,
                        link: block.sourceUrl == null
                            ? null
                            : UrlLink(block.sourceUrl!),
                      ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
