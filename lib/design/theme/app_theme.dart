import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';

/// Runtime accessibility/appearance effects (from settings + OS).
@immutable
class AppEffects {
  const AppEffects({
    required this.reduceMotion,
    required this.reduceTransparency,
    required this.desktop,
  });
  final bool reduceMotion;
  final bool reduceTransparency;
  final bool desktop;
}

/// The design system bundle exposed through [ThemeData.extensions].
@immutable
class AppDesign extends ThemeExtension<AppDesign> {
  const AppDesign({
    required this.colors,
    required this.text,
    required this.effects,
  });
  final AppColors colors;
  final AppTypography text;
  final AppEffects effects;

  @override
  AppDesign copyWith({
    AppColors? colors,
    AppTypography? text,
    AppEffects? effects,
  }) => AppDesign(
    colors: colors ?? this.colors,
    text: text ?? this.text,
    effects: effects ?? this.effects,
  );

  // Theme changes animate as a cross-fade at the app level; snapping the
  // tokens avoids blending incompatible styles.
  @override
  AppDesign lerp(AppDesign? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension AppDesignContext on BuildContext {
  AppDesign get design => Theme.of(this).extension<AppDesign>()!;
  AppColors get colors => design.colors;
  AppTypography get text => design.text;

  /// Reduced motion from the OS *or* the in-app setting.
  bool get reduceMotion =>
      design.effects.reduceMotion ||
      (MediaQuery.maybeDisableAnimationsOf(this) ?? false);

  /// Solid materials (setting, or high contrast).
  bool get reduceTransparency =>
      design.effects.reduceTransparency || colors.highContrast;

  bool get isDesktop => design.effects.desktop;
}

bool isDesktopPlatform(TargetPlatform p) =>
    p == TargetPlatform.macOS ||
    p == TargetPlatform.windows ||
    p == TargetPlatform.linux;

/// SF Pro may only be used on Apple platforms; elsewhere we bundle Inter.
String? fontFamilyFor(TargetPlatform p) =>
    p == TargetPlatform.macOS || p == TargetPlatform.iOS ? null : 'Inter';

ThemeData buildAppTheme({
  required Brightness brightness,
  required bool highContrast,
  required TargetPlatform platform,
  required double readingScale,
  required bool reduceMotion,
  required bool reduceTransparency,
}) {
  final desktop = isDesktopPlatform(platform);
  final colors = AppColors.resolve(
    brightness: brightness,
    highContrast: highContrast,
    desktop: desktop,
  );
  final family = fontFamilyFor(platform);
  final text = AppTypography.build(
    desktop: desktop,
    fontFamily: family,
    color: colors.label,
    readingScale: readingScale,
  );
  final design = AppDesign(
    colors: colors,
    text: text,
    effects: AppEffects(
      reduceMotion: reduceMotion,
      reduceTransparency: reduceTransparency,
      desktop: desktop,
    ),
  );
  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    fontFamily: family,
    platform: platform,
  );
  return base.copyWith(
    extensions: [design],
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: colors.fill,
    focusColor: colors.tint.withValues(alpha: 0.2),
    dividerColor: colors.separator,
    colorScheme: base.colorScheme.copyWith(
      primary: colors.tint,
      onPrimary: colors.onTint,
      surface: colors.surface,
      onSurface: colors.label,
      error: colors.danger,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: family,
      bodyColor: colors.label,
      displayColor: colors.label,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.tint,
      selectionColor: colors.tint.withValues(alpha: 0.3),
      selectionHandleColor: colors.tint,
    ),
    iconTheme: IconThemeData(color: colors.tint, size: 22),
    tooltipTheme: TooltipThemeData(
      decoration: ShapeDecoration(
        color: colors.popoverFill,
        shape: const StadiumBorder(),
      ),
      textStyle: text.footnote,
      waitDuration: const Duration(milliseconds: 600),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: _DesktopPageTransitionsBuilder(),
        TargetPlatform.windows: _DesktopPageTransitionsBuilder(),
        TargetPlatform.linux: _DesktopPageTransitionsBuilder(),
      },
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: colors.tint,
      scaffoldBackgroundColor: colors.background,
      barBackgroundColor: colors.barFill,
      textTheme: CupertinoTextThemeData(
        primaryColor: colors.tint,
        textStyle: text.body,
      ),
    ),
  );
}

/// Desktop: content cross-fades with a slight scale instead of sliding.
class _DesktopPageTransitionsBuilder extends PageTransitionsBuilder {
  const _DesktopPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return FadeTransition(opacity: curved, child: child);
    }
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween(begin: 0.98, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}
