import 'package:flutter/widgets.dart';

/// 4-pt spacing grid (plan.md §9.4).
abstract final class AppSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double hit = 44;

  /// Minimum touch target: 48 dp on touch platforms, 40 on desktop.
  static double touch(bool desktop) => desktop ? 40 : 48;
}

/// Continuous-corner radii.
abstract final class AppRadii {
  static const double control = 8;
  static const double button = 12;
  static const double cell = 12;
  static const double card = 16;
  static const double reviewCard = 24;
  static const double sheet = 28;

  static RoundedSuperellipseBorder shape(double r) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(Radius.circular(r)),
  );
}

/// Width breakpoints (claude.md: bottom navigation below 600).
enum LayoutSize {
  compact,
  medium,
  expanded;

  static LayoutSize of(double width) {
    if (width < 600) return LayoutSize.compact;
    if (width < 1024) return LayoutSize.medium;
    return LayoutSize.expanded;
  }

  static LayoutSize fromContext(BuildContext context) =>
      of(MediaQuery.sizeOf(context).width);
}

/// Horizontal page margin for a width.
double pageMargin(double width) {
  if (width >= 1024) return AppSpace.xxl;
  if (width >= 600) return AppSpace.xl;
  return width >= 390 ? AppSpace.lg : AppSpace.md;
}
