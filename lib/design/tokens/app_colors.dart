import 'package:cupertino_ui/cupertino_ui.dart';

/// Semantic colors (plan.md §9.2), resolved from Apple's dynamic system
/// colors for light/dark and normal/high contrast.
@immutable
class AppColors {
  const AppColors({
    required this.brightness,
    required this.highContrast,
    required this.tint,
    required this.onTint,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.separator,
    required this.fill,
    required this.fillStrong,
    required this.success,
    required this.successText,
    required this.warning,
    required this.danger,
    required this.barFill,
    required this.sidebarFill,
    required this.popoverFill,
    required this.glassEdge,
    required this.scrim,
    required this.shadow,
    required this.codeBackground,
    required this.trackTints,
    required this.codeColors,
  });

  final Brightness brightness;
  final bool highContrast;
  final Color tint;
  final Color onTint;
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color label;
  final Color secondaryLabel;
  final Color tertiaryLabel;
  final Color separator;
  final Color fill;
  final Color fillStrong;
  final Color success;

  /// Green that is readable as text (the system green is not, in light mode).
  final Color successText;
  final Color warning;
  final Color danger;
  final Color barFill;
  final Color sidebarFill;
  final Color popoverFill;
  final Color glassEdge;
  final Color scrim;
  final Color shadow;
  final Color codeBackground;
  final Map<String, Color> trackTints;
  final Map<String, Color> codeColors;

  bool get isDark => brightness == Brightness.dark;

  Color trackTint(String name) => trackTints[name] ?? trackTints['gray']!;

  /// Code token color (highlight.js class names from the pipeline).
  Color? codeColor(String? kind) {
    if (kind == null) return null;
    for (final part in kind.split(RegExp(r'[\s_.-]'))) {
      final c = codeColors[part];
      if (c != null) return c;
    }
    return null;
  }

  static Color _pick(CupertinoDynamicColor c, Brightness b, bool hc) {
    if (b == Brightness.dark) return hc ? c.darkHighContrastColor : c.darkColor;
    return hc ? c.highContrastColor : c.color;
  }

  static AppColors resolve({
    required Brightness brightness,
    required bool highContrast,
    required bool desktop,
  }) {
    Color p(CupertinoDynamicColor c) => _pick(c, brightness, highContrast);
    final dark = brightness == Brightness.dark;
    final background = dark
        ? (desktop ? const Color(0xFF1C1C1E) : const Color(0xFF000000))
        : p(CupertinoColors.systemGroupedBackground);
    final surface = dark
        ? (desktop ? const Color(0xFF2C2C2E) : const Color(0xFF1C1C1E))
        : const Color(0xFFFFFFFF);
    return AppColors(
      brightness: brightness,
      highContrast: highContrast,
      // Text-safe variants of Apple's system colors (WCAG AA ≥ 4.5:1 on the
      // backgrounds we use); high contrast keeps Apple's accessible values.
      tint: highContrast
          ? p(CupertinoColors.systemBlue)
          : (dark ? const Color(0xFF409CFF) : const Color(0xFF0066DD)),
      onTint: const Color(0xFFFFFFFF),
      background: background,
      surface: surface,
      surfaceRaised: dark ? const Color(0xFF3A3A3C) : const Color(0xFFFFFFFF),
      label: p(CupertinoColors.label),
      secondaryLabel: highContrast
          ? p(CupertinoColors.secondaryLabel)
          : (dark ? const Color(0xFF98989F) : const Color(0xFF6C6C70)),
      tertiaryLabel: p(CupertinoColors.tertiaryLabel),
      separator: p(CupertinoColors.separator),
      fill: p(CupertinoColors.tertiarySystemFill),
      fillStrong: p(CupertinoColors.systemFill),
      success: p(CupertinoColors.systemGreen),
      successText: dark ? const Color(0xFF30D158) : const Color(0xFF1F7A35),
      warning: p(CupertinoColors.systemOrange),
      danger: p(CupertinoColors.systemRed),
      barFill: dark ? const Color(0xB31C1C1E) : const Color(0xB8FFFFFF),
      sidebarFill: dark ? const Color(0xD11C1C1E) : const Color(0xCCF2F2F7),
      popoverFill: dark ? const Color(0xEB2C2C2E) : const Color(0xEBFFFFFF),
      glassEdge: dark ? const Color(0x1FFFFFFF) : const Color(0x66FFFFFF),
      scrim: const Color(0x66000000),
      shadow: dark ? const Color(0x66000000) : const Color(0x1F000000),
      codeBackground: dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
      trackTints: {
        'gray': p(CupertinoColors.systemGrey),
        'indigo': p(CupertinoColors.systemIndigo),
        'blue': p(CupertinoColors.systemBlue),
        'teal': p(CupertinoColors.systemTeal),
        'orange': p(CupertinoColors.systemOrange),
        'purple': p(CupertinoColors.systemPurple),
        'green': p(CupertinoColors.systemGreen),
        'red': p(CupertinoColors.systemRed),
        'pink': p(CupertinoColors.systemPink),
        'yellow': p(CupertinoColors.systemYellow),
      },
      // Xcode's default source-editor palette.
      codeColors: dark
          ? const {
              'keyword': Color(0xFFFC5FA3),
              'built': Color(0xFFA167E6),
              'literal': Color(0xFFFC5FA3),
              'string': Color(0xFFFC6A5D),
              'number': Color(0xFFD0BF69),
              'comment': Color(0xFF7F8C98),
              'title': Color(0xFF67B7A4),
              'function': Color(0xFF67B7A4),
              'params': Color(0xFFD0A8FF),
              'meta': Color(0xFFFD8F3F),
              'type': Color(0xFF5DD8FF),
            }
          : const {
              'keyword': Color(0xFF9B2393),
              'built': Color(0xFF6C36A9),
              'literal': Color(0xFF9B2393),
              'string': Color(0xFFC41A16),
              'number': Color(0xFF1C00CF),
              'comment': Color(0xFF5D6C79),
              'title': Color(0xFF326D74),
              'function': Color(0xFF326D74),
              'params': Color(0xFF5C2699),
              'meta': Color(0xFF643820),
              'type': Color(0xFF0B4F79),
            },
    );
  }
}
