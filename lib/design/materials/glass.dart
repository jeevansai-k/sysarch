import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

enum GlassKind { bar, sidebar, popover }

List<double> _saturation(double s) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final i = 1 - s;
  return [
    lr * i + s, lg * i, lb * i, 0, 0, //
    lr * i, lg * i + s, lb * i, 0, 0, //
    lr * i, lg * i, lb * i + s, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}

/// Translucent material (plan.md §9.5): blur + saturation + a light edge.
/// Falls back to a solid fill when Reduce transparency / high contrast is on.
class GlassMaterial extends StatelessWidget {
  const GlassMaterial({
    super.key,
    required this.child,
    this.kind = GlassKind.bar,
    this.shape = const RoundedSuperellipseBorder(),
    this.edge = true,
  });

  final Widget child;
  final GlassKind kind;
  final ShapeBorder shape;
  final bool edge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final solid = context.reduceTransparency;
    final fill = switch (kind) {
      GlassKind.bar => c.barFill,
      GlassKind.sidebar => c.sidebarFill,
      GlassKind.popover => c.popoverFill,
    };
    final color = solid ? fill.withValues(alpha: 1) : fill;
    final decorated = DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: shape is RoundedSuperellipseBorder && edge
            ? (shape as RoundedSuperellipseBorder).copyWith(
                side: BorderSide(
                  color: solid ? c.separator : c.glassEdge,
                  width: 0.5,
                ),
              )
            : shape,
      ),
      child: child,
    );
    if (solid) return decorated;
    final sigma = kind == GlassKind.popover ? 30.0 : 24.0;
    return RepaintBoundary(
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ui.ImageFilter.compose(
            outer: ui.ColorFilter.matrix(_saturation(1.8)),
            inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          ),
          child: decorated,
        ),
      ),
    );
  }
}
