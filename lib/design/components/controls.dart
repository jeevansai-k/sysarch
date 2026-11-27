import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_metrics.dart';
import 'pressable.dart';

enum AppButtonStyle { filled, tinted, plain }

/// Capsule button (filled / tinted / plain).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = AppButtonStyle.filled,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonStyle style;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (style) {
      AppButtonStyle.filled => (c.tint, c.onTint),
      AppButtonStyle.tinted => (
        c.tint.withValues(alpha: c.isDark ? 0.24 : 0.14),
        c.tint,
      ),
      AppButtonStyle.plain => (const Color(0x00000000), c.tint),
    };
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            style: context.text.headline.copyWith(color: fg),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      hoverFill: false,
      borderRadius: 100,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: AppSpace.touch(context.isDesktop),
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: style == AppButtonStyle.plain ? 8 : 20,
              vertical: 10,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Toolbar icon button with a 44 pt hit target and a tooltip label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      borderRadius: 22,
      child: SizedBox.square(
        dimension: AppSpace.touch(context.isDesktop),
        child: Icon(icon, size: 22, color: color ?? context.colors.tint),
      ),
    );
  }
}

/// Icon on a tinted continuous-corner square (Settings-style).
class TintedIcon extends StatelessWidget {
  const TintedIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 30,
  });
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: color,
          shape: AppRadii.shape(size * 0.24),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * 0.6, color: const Color(0xFFFFFFFF)),
        ),
      ),
    );
  }
}

/// Circular progress with semantics. Never relies on color alone: callers
/// pair it with a percentage label, and the semantics read the value.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 28,
    this.stroke = 3.5,
    this.color,
    this.semanticLabel,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final String? semanticLabel;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).floor()} percent',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            value: v,
            track: c.fillStrong,
            color: color ?? c.tint,
            stroke: stroke,
          ),
          child: child == null ? null : Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.track,
    required this.color,
    required this.stroke,
  });
  final double value;
  final Color track;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    if (value > 0) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        p..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}

/// Labeled segmented control (wraps CupertinoSlidingSegmentedControl).
class AppSegmented<T extends Object> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.label,
  });
  final Map<T, String> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: label,
      child: CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        backgroundColor: c.fill,
        thumbColor: c.isDark ? c.surfaceRaised : c.surface,
        onValueChanged: (v) {
          if (v != null) onChanged(v);
        },
        children: {
          for (final e in values.entries)
            e.key: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: context.isDesktop ? 4 : 14,
              ),
              child: Text(
                e.value,
                style: context.text.subheadline.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        },
      ),
    );
  }
}

/// Centered empty / error state.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: c.tertiaryLabel),
              const SizedBox(height: AppSpace.md),
              Text(
                title,
                style: context.text.title3,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  message!,
                  style: context.text.body.copyWith(color: c.secondaryLabel),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: AppSpace.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Small activity indicator.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.label = 'Loading'});
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: CupertinoActivityIndicator(color: context.colors.secondaryLabel),
  );
}
