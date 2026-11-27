import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Apple-style type scale (plan.md §9.3). Touch layouts use iOS sizes;
/// desktop chrome is one step smaller. Long-form lesson text uses looser
/// leading and a measure limit.
@immutable
class AppTypography {
  const AppTypography({
    required this.largeTitle,
    required this.title1,
    required this.title2,
    required this.title3,
    required this.headline,
    required this.body,
    required this.reading,
    required this.callout,
    required this.subheadline,
    required this.footnote,
    required this.caption,
    required this.code,
    required this.readingMeasure,
  });

  final TextStyle largeTitle;
  final TextStyle title1;
  final TextStyle title2;
  final TextStyle title3;
  final TextStyle headline;
  final TextStyle body;
  final TextStyle reading;
  final TextStyle callout;
  final TextStyle subheadline;
  final TextStyle footnote;
  final TextStyle caption;
  final TextStyle code;

  /// Max width of lesson text (≈ 68–72 characters).
  final double readingMeasure;

  /// Inter's published dynamic-metrics tracking, in em.
  static double interTrackingEm(double size) =>
      -0.0223 + 0.185 * math.exp(-0.1745 * size);

  static AppTypography build({
    required bool desktop,
    required String? fontFamily,
    required Color color,
    double readingScale = 1.0,
  }) {
    final inter = fontFamily == 'Inter';
    TextStyle s(double size, double leading, FontWeight weight) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      height: leading / size,
      fontWeight: weight,
      letterSpacing: inter ? interTrackingEm(size) * size : null,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
    const r = FontWeight.w400, sb = FontWeight.w600, b = FontWeight.w700;
    final readingSize = (desktop ? 16.0 : 17.0) * readingScale;
    final readingLeading = readingSize * (desktop ? 26 / 16 : 27 / 17);
    if (desktop) {
      return AppTypography(
        largeTitle: s(26, 32, b),
        title1: s(22, 28, b),
        title2: s(17, 22, b),
        title3: s(15, 20, sb),
        headline: s(14, 20, sb),
        body: s(14, 20, r),
        reading: s(readingSize, readingLeading, r),
        callout: s(13, 18, r),
        subheadline: s(12, 16, r),
        footnote: s(12, 16, r),
        caption: s(11, 14, r),
        code: TextStyle(
          fontFamily: 'JetBrainsMono',
          fontSize: 13 * readingScale,
          height: 1.5,
          color: color,
        ),
        readingMeasure: 72 * readingSize * 0.52,
      );
    }
    return AppTypography(
      largeTitle: s(34, 41, b),
      title1: s(28, 34, b),
      title2: s(22, 28, b),
      title3: s(20, 25, sb),
      headline: s(17, 22, sb),
      body: s(17, 22, r),
      reading: s(readingSize, readingLeading, r),
      callout: s(16, 21, r),
      subheadline: s(15, 20, r),
      footnote: s(13, 18, r),
      caption: s(12, 16, r),
      code: TextStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: 14 * readingScale,
        height: 1.5,
        color: color,
      ),
      readingMeasure: 68 * readingSize * 0.52,
    );
  }
}
