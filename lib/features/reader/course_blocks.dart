import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../design/components/controls.dart';
import '../../design/components/overlays.dart';
import '../../design/components/pressable.dart';
import '../../design/theme/app_theme.dart';
import '../../design/tokens/app_metrics.dart';
import '../../domain/models/blocks.dart';
import 'block_views.dart';

/// "Check yourself": answer before reading on (retrieval practice).
class CheckView extends StatefulWidget {
  const CheckView({super.key, required this.block, required this.id});
  final CheckBlock block;
  final String id;

  @override
  State<CheckView> createState() => _CheckViewState();
}

class _CheckViewState extends State<CheckView> {
  int? _picked;
  bool _revealed = false;

  void _pick(int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      _revealed = true;
    });
    HapticFeedback.selectionClick();
    final right = i == widget.block.answer;
    SemanticsService.sendAnnouncement(
      View.of(context),
      right ? 'Correct' : 'Not quite',
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final b = widget.block;
    final dur = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final style = t.reading.copyWith(
      fontSize: (t.reading.fontSize ?? 17) * 0.94,
    );

    final options = <Widget>[];
    for (var i = 0; i < b.options.length; i++) {
      final picked = _picked == i;
      final correct = i == b.answer;
      final show = _picked != null;
      final Color? edge = !show
          ? null
          : correct
          ? c.success
          : (picked ? c.danger : null);
      final label = String.fromCharCode(65 + i);
      options.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.xs),
          child: Pressable(
            onPressed: show ? null : () => _pick(i),
            semanticLabel: [
              'Option $label: ${runsText(b.options[i])}',
              if (show && correct) 'correct answer',
              if (show && picked && !correct) 'your answer, incorrect',
            ].join(', '),
            excludeSemantics: true,
            minTouchTarget: true,
            borderRadius: AppRadii.cell,
            pressedScale: 0.99,
            child: AnimatedContainer(
              duration: dur,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: ShapeDecoration(
                color: edge == null
                    ? c.surfaceRaised
                    : edge.withValues(alpha: c.isDark ? 0.22 : 0.12),
                shape: AppRadii.shape(AppRadii.cell).copyWith(
                  side: BorderSide(
                    color: edge ?? c.separator,
                    width: edge == null ? 0.5 : 1.5,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      label,
                      style: style.copyWith(
                        color: edge ?? c.secondaryLabel,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: RichRuns(runs: b.options[i], style: style),
                  ),
                  if (show && (correct || picked))
                    Padding(
                      padding: const EdgeInsets.only(left: 8, top: 2),
                      child: Icon(
                        correct
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.xmark_circle_fill,
                        size: 20,
                        color: correct ? c.success : c.danger,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.tint.withValues(alpha: c.isDark ? 0.12 : 0.06),
        shape: AppRadii.shape(AppRadii.card).copyWith(
          side: BorderSide(color: c.tint.withValues(alpha: 0.35), width: 1),
        ),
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
          children: [
            Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(CupertinoIcons.question_circle, size: 18, color: c.tint),
                  const SizedBox(width: 6),
                  Text(
                    'Check yourself',
                    style: t.footnote.copyWith(
                      color: c.tint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            BlockList(
              blocks: b.prompt,
              idPrefix: '${widget.id}/q',
              style: style,
            ),
            ...options,
            if (!b.choice && !_revealed)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    label: 'Show answer',
                    icon: CupertinoIcons.eye,
                    style: AppButtonStyle.tinted,
                    onPressed: () => setState(() => _revealed = true),
                  ),
                ),
              ),
            AnimatedSize(
              duration: dur,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: !_revealed
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (b.choice && _picked != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                _picked == b.answer ? 'Correct.' : 'Not quite.',
                                style: t.subheadline.copyWith(
                                  color: _picked == b.answer
                                      ? c.successText
                                      : c.danger,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          BlockList(
                            blocks: b.explanation,
                            idPrefix: '${widget.id}/a',
                            style: style,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Highlighted box: pitfall, numbers to know, trade-off, example …
class CalloutView extends StatelessWidget {
  const CalloutView({super.key, required this.block, required this.id});
  final CalloutBlock block;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final (Color color, IconData icon) = switch (block.kind) {
      CalloutKind.note => (c.tint, CupertinoIcons.info_circle),
      CalloutKind.definition => (c.tint, CupertinoIcons.book),
      CalloutKind.numbers => (c.tint, CupertinoIcons.number),
      CalloutKind.tip => (c.successText, CupertinoIcons.lightbulb),
      CalloutKind.interview => (c.successText, CupertinoIcons.person_2),
      CalloutKind.pitfall => (
        c.warning,
        CupertinoIcons.exclamationmark_triangle,
      ),
      CalloutKind.tradeoff => (
        c.warning,
        CupertinoIcons.arrow_right_arrow_left,
      ),
      CalloutKind.example => (c.secondaryLabel, CupertinoIcons.lab_flask),
    };
    final title = block.title == null
        ? block.kind.label
        : '${block.kind.label}: ${block.title}';
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color.withValues(alpha: c.isDark ? 0.15 : 0.08),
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
          children: [
            Semantics(
              header: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: t.subheadline.copyWith(
                        color: c.label,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            BlockList(
              blocks: block.blocks,
              idPrefix: id,
              style: t.reading.copyWith(
                fontSize: (t.reading.fontSize ?? 17) * 0.94,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saves a rendered diagram into Notes (provided by the reader).
class DiagramActions extends InheritedWidget {
  const DiagramActions({super.key, required this.onSave, required super.child});
  final Future<void> Function(Uint8List png, double aspect, String caption)
  onSave;
  static DiagramActions? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DiagramActions>();
  @override
  bool updateShouldNotify(DiagramActions old) => old.onSave != onSave;
}

/// An original architecture diagram. Tap to zoom.
class DiagramView extends StatelessWidget {
  const DiagramView({super.key, required this.block});
  final DiagramBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onPressed: () => _openDiagram(context, block),
          semanticLabel: 'Diagram: ${block.alt}',
          semanticHint: 'Double tap to zoom',
          excludeSemantics: true,
          hoverFill: false,
          pressedScale: 0.99,
          borderRadius: AppRadii.card,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.surface,
              shape: AppRadii.shape(AppRadii.card)
                  .copyWith(side: BorderSide(color: c.separator, width: 0.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.sm),
              child: LayoutBuilder(
                builder: (context, box) =>
                    DiagramCanvas(block: block, width: box.maxWidth),
              ),
            ),
          ),
        ),
        if (block.caption != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              block.caption!,
              style: t.footnote.copyWith(color: c.secondaryLabel),
            ),
          ),
      ],
    );
  }
}

Future<void> _openDiagram(BuildContext context, DiagramBlock block) {
  final save = DiagramActions.of(context)?.onSave;
  return showPanel<void>(
    context,
    title: block.caption ?? 'Diagram',
    builder: (ctx) => _DiagramZoom(block: block, onSave: save),
  );
}

class _DiagramZoom extends StatefulWidget {
  const _DiagramZoom({required this.block, this.onSave});
  final DiagramBlock block;
  final Future<void> Function(Uint8List png, double aspect, String caption)?
  onSave;
  @override
  State<_DiagramZoom> createState() => _DiagramZoomState();
}

class _DiagramZoomState extends State<_DiagramZoom> {
  final _boundary = GlobalKey();
  bool _saved = false;

  Future<void> _save() async {
    final ro = _boundary.currentContext?.findRenderObject();
    if (ro is! RenderRepaintBoundary || widget.onSave == null) return;
    final image = await ro.toImage(pixelRatio: 2.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final aspect = image.width / image.height;
    image.dispose();
    if (data == null) return;
    await widget.onSave!(
      data.buffer.asUint8List(),
      aspect,
      widget.block.caption ?? widget.block.alt,
    );
    if (!mounted) return;
    setState(() => _saved = true);
    showToast(context, 'Saved to Notes', icon: CupertinoIcons.checkmark_alt);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final width = math.max(640.0, widget.block.cols * 170.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        0,
        AppSpace.md,
        AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(AppRadii.cell),
              child: ColoredBox(
                color: c.surface,
                child: InteractiveViewer(
                  constrained: false,
                  minScale: 0.3,
                  maxScale: 4,
                  boundaryMargin: const EdgeInsets.all(80),
                  child: RepaintBoundary(
                    key: _boundary,
                    child: ColoredBox(
                      color: c.surface,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.md),
                        child: DiagramCanvas(block: widget.block, width: width),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            widget.block.alt,
            style: context.text.footnote.copyWith(color: c.secondaryLabel),
          ),
          if (widget.onSave != null) ...[
            const SizedBox(height: AppSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: _saved ? 'Saved to Notes' : 'Add to Notes',
                icon: _saved
                    ? CupertinoIcons.checkmark_alt
                    : CupertinoIcons.square_pencil,
                style: AppButtonStyle.tinted,
                onPressed: _saved ? null : _save,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

IconData _nodeIcon(DiagramNodeKind k) => switch (k) {
  DiagramNodeKind.client => CupertinoIcons.device_laptop,
  DiagramNodeKind.service => CupertinoIcons.gear_alt,
  DiagramNodeKind.db => CupertinoIcons.square_stack_3d_up,
  DiagramNodeKind.cache => CupertinoIcons.bolt,
  DiagramNodeKind.queue => CupertinoIcons.tray_2,
  DiagramNodeKind.store => CupertinoIcons.archivebox,
  DiagramNodeKind.lb => CupertinoIcons.arrow_branch,
  DiagramNodeKind.cdn => CupertinoIcons.globe,
  DiagramNodeKind.external => CupertinoIcons.cloud,
  DiagramNodeKind.note => CupertinoIcons.text_bubble,
};

/// Lays nodes on a grid and draws groups, arrows and labels.
class DiagramCanvas extends StatelessWidget {
  const DiagramCanvas({super.key, required this.block, required this.width});
  final DiagramBlock block;
  final double width;

  static const _nodeH = 52.0;
  static const _rowGap = 46.0;
  static const _pad = 14.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final cols = math.max(1, block.cols);
    final rows = math.max(1, block.rows);
    final colW = (width - _pad * 2) / cols;
    final nodeW = math.min(colW - 14, 170.0);
    final height = _pad * 2 + rows * _nodeH + (rows - 1) * _rowGap + 18;
    final rects = <String, Rect>{
      for (final n in block.nodes)
        n.id: Rect.fromCenter(
          center: Offset(
            _pad + colW * (n.col + 0.5),
            _pad + 18 + n.row * (_nodeH + _rowGap) + _nodeH / 2,
          ),
          width: nodeW,
          height: _nodeH,
        ),
    };
    final labelStyle = t.caption.copyWith(color: c.secondaryLabel, height: 1.1);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DiagramPainter(
                block: block,
                rects: rects,
                line: c.secondaryLabel,
                groupFill: c.fill,
                groupEdge: c.separator,
                labelBg: c.surface,
                labelStyle: labelStyle,
                groupStyle: t.caption.copyWith(
                  color: c.secondaryLabel,
                  fontWeight: FontWeight.w600,
                ),
                textDirection: Directionality.of(context),
              ),
            ),
          ),
          for (final n in block.nodes)
            Positioned.fromRect(
              rect: rects[n.id]!,
              child: _NodeBox(node: n),
            ),
          // Arrow labels go above the boxes so short arrows keep them.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _DiagramPainter(
                  block: block,
                  rects: rects,
                  line: c.secondaryLabel,
                  groupFill: c.fill,
                  groupEdge: c.separator,
                  labelBg: c.surface,
                  labelStyle: labelStyle,
                  groupStyle: labelStyle,
                  textDirection: Directionality.of(context),
                  labelsOnly: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NodeBox extends StatelessWidget {
  const _NodeBox({required this.node});
  final DiagramNode node;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final accent = switch (node.kind) {
      DiagramNodeKind.db || DiagramNodeKind.store => c.tint,
      DiagramNodeKind.cache => c.warning,
      DiagramNodeKind.queue => c.successText,
      DiagramNodeKind.client || DiagramNodeKind.external => c.secondaryLabel,
      DiagramNodeKind.note => c.tertiaryLabel,
      _ => c.label,
    };
    final isNote = node.kind == DiagramNodeKind.note;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: isNote ? null : c.surfaceRaised,
        shape: AppRadii.shape(10).copyWith(
          side: BorderSide(
            color: isNote ? c.separator : accent.withValues(alpha: 0.55),
            width: isNote ? 0.8 : 1.2,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isNote) ...[
              Icon(_nodeIcon(node.kind), size: 14, color: accent),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    node.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: t.caption.copyWith(
                      color: c.label,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                  if (node.note != null)
                    Text(
                      node.note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: t.caption.copyWith(
                        color: c.secondaryLabel,
                        fontSize: 10,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagramPainter extends CustomPainter {
  _DiagramPainter({
    required this.block,
    required this.rects,
    required this.line,
    required this.groupFill,
    required this.groupEdge,
    required this.labelBg,
    required this.labelStyle,
    required this.groupStyle,
    required this.textDirection,
    this.labelsOnly = false,
  });

  /// Paints only the arrow labels (a second layer above the nodes).
  final bool labelsOnly;
  final DiagramBlock block;
  final Map<String, Rect> rects;
  final Color line;
  final Color groupFill;
  final Color groupEdge;
  final Color labelBg;
  final TextStyle labelStyle;
  final TextStyle groupStyle;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (labelsOnly) {
      _paintLabels(canvas);
      return;
    }
    // Groups behind everything.
    for (final g in block.groups) {
      final members = g.nodeIds.map((id) => rects[id]).whereType<Rect>();
      if (members.isEmpty) continue;
      var r = members.first;
      for (final m in members.skip(1)) {
        r = r.expandToInclude(m);
      }
      r = Rect.fromLTRB(r.left - 9, r.top - 25, r.right + 9, r.bottom + 9);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(12));
      canvas.drawRRect(rr, Paint()..color = groupFill);
      _dashed(
        canvas,
        Path()..addRRect(rr),
        Paint()
          ..color = groupEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      final tp = TextPainter(
        text: TextSpan(text: g.label, style: groupStyle),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: r.width - 16);
      tp.paint(canvas, Offset(r.left + 8, r.top + 5));
    }

    final stroke = Paint()
      ..color = line
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final head = Paint()..color = line;
    for (final e in block.edges) {
      final a = rects[e.from], b = rects[e.to];
      if (a == null || b == null) continue;
      final p1 = _edgePoint(a, b.center);
      final p2 = _edgePoint(b, a.center);
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy);
      if (e.dashed) {
        _dashed(canvas, path, stroke);
      } else {
        canvas.drawPath(path, stroke);
      }
      if (e.arrow) _arrow(canvas, p1, p2, head);
      if (e.both) _arrow(canvas, p2, p1, head);
    }
  }

  void _paintLabels(Canvas canvas) {
    for (final e in block.edges) {
      final a = rects[e.from], b = rects[e.to];
      if (a == null || b == null || e.label == null) continue;
      final p1 = _edgePoint(a, b.center);
      final p2 = _edgePoint(b, a.center);
      final d = p2 - p1;
      final horizontal = d.dx.abs() > d.dy.abs();
      final tp = TextPainter(
        text: TextSpan(text: e.label, style: labelStyle),
        textDirection: textDirection,
        textAlign: TextAlign.center,
        maxLines: 2,
      )..layout(maxWidth: horizontal ? math.max(60, d.distance + 40) : 120);
      final mid = Offset.lerp(p1, p2, 0.5)!;
      // Sideways arrows carry their label just above the line.
      final centre = horizontal ? mid.translate(0, -(tp.height / 2 + 5)) : mid;
      final box = Rect.fromCenter(
        center: centre,
        width: tp.width + 8,
        height: tp.height + 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(4)),
        Paint()..color = labelBg,
      );
      tp.paint(canvas, Offset(box.left + 4, box.top + 2));
    }
  }

  /// Where the line from [r]'s center toward [toward] leaves the box.
  static Offset _edgePoint(Rect r, Offset toward) {
    final c = r.center;
    final d = toward - c;
    if (d.distance == 0) return c;
    final sx = d.dx == 0 ? double.infinity : (r.width / 2 + 2) / d.dx.abs();
    final sy = d.dy == 0 ? double.infinity : (r.height / 2 + 2) / d.dy.abs();
    final s = math.min(sx, sy);
    return c + d * s;
  }

  static void _arrow(Canvas canvas, Offset from, Offset to, Paint paint) {
    final angle = (to - from).direction;
    const len = 8.0, spread = 0.45;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
        to.dx - len * math.cos(angle - spread),
        to.dy - len * math.sin(angle - spread),
      )
      ..lineTo(
        to.dx - len * math.cos(angle + spread),
        to.dy - len * math.sin(angle + spread),
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  static void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DiagramPainter old) =>
      old.block != block || old.line != line || old.labelBg != labelBg;
}
