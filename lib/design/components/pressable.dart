import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_metrics.dart';

/// Tap target with Apple-style feedback (plan.md §9.1 Response):
/// dims and scales on pointer-down, hover fill on desktop, keyboard focus
/// ring, Enter/Space activation, and semantics as a button.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onPressed,
    this.semanticLabel,
    this.semanticHint,
    this.pressedScale = 0.97,
    this.hoverFill = true,
    this.borderRadius = 10,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.excludeSemantics = false,
    this.minTouchTarget = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? semanticHint;
  final double pressedScale;
  final bool hoverFill;
  final double borderRadius;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool? selected;
  final bool excludeSemantics;

  /// Pad the hit area to the platform minimum (48 dp on touch devices)
  /// without changing the visual size.
  final bool minTouchTarget;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool v) {
    if (_pressed != v && mounted) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduce = context.reduceMotion;
    final radius = BorderRadius.circular(widget.borderRadius);
    Widget child = AnimatedOpacity(
      opacity: !_enabled ? 0.4 : (_pressed ? 0.6 : 1),
      duration: Duration(milliseconds: _pressed ? 60 : 160),
      child: widget.child,
    );
    if (!reduce) {
      child = AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1,
        duration: Duration(milliseconds: _pressed ? 100 : 220),
        curve: Curves.easeOutCubic,
        child: child,
      );
    }
    child = DecoratedBox(
      decoration: ShapeDecoration(
        color: widget.hoverFill && _hovered && _enabled
            ? c.fill
            : const Color(0x00000000),
        shape: RoundedSuperellipseBorder(
          borderRadius: radius,
          side: _focused
              ? BorderSide(color: c.tint, width: 2)
              : BorderSide.none,
        ),
      ),
      child: child,
    );
    if (widget.minTouchTarget) {
      final min = AppSpace.touch(context.isDesktop);
      child = ConstrainedBox(
        constraints: BoxConstraints(minWidth: min, minHeight: min),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      );
    }
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed?.call();
            return null;
          },
        ),
      },
      child: Semantics(
        button: true,
        enabled: _enabled,
        selected: widget.selected,
        label: widget.semanticLabel,
        hint: widget.semanticHint,
        excludeSemantics: widget.excludeSemantics,
        onTap: widget.onPressed,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          child: child,
        ),
      ),
    );
  }
}
