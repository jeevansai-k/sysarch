import 'package:flutter/widgets.dart';

import '../components/pressable.dart';
import '../materials/glass.dart';
import '../theme/app_theme.dart';
import '../tokens/app_metrics.dart';
import 'app_page.dart';

@immutable
class NavDestination {
  const NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? badge;
}

/// Bottom tab bar below 600 pt, an icon rail up to 1024 pt, and a sidebar
/// beyond (claude.md UI requirements, plan.md §10.2).
class AdaptiveNavScaffold extends StatelessWidget {
  const AdaptiveNavScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.body,
    this.footer = const [],
    this.appTitle = 'Sysarch',
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget body;

  /// Extra destinations at the bottom of rail/sidebar (e.g. Settings).
  final List<({IconData icon, String label, VoidCallback onTap})> footer;
  final String appTitle;

  static const tabBarHeight = 62.0;

  @override
  Widget build(BuildContext context) {
    final size = LayoutSize.fromContext(context);
    final c = context.colors;
    switch (size) {
      case LayoutSize.compact:
        final media = MediaQuery.of(context);
        final inset = tabBarHeight + 12 + media.padding.bottom.clamp(8.0, 40.0);
        return ColoredBox(
          color: c.background,
          child: Stack(
            children: [
              Positioned.fill(
                child: MediaQuery(
                  data: media.copyWith(
                    padding: media.padding.copyWith(bottom: inset),
                  ),
                  child: body,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: media.padding.bottom.clamp(8.0, 40.0),
                child: Center(
                  child: _FloatingTabBar(
                    destinations: destinations,
                    selected: selectedIndex,
                    onSelect: onSelect,
                  ),
                ),
              ),
            ],
          ),
        );
      case LayoutSize.medium:
        return ColoredBox(
          color: c.background,
          child: Row(
            children: [
              _Rail(
                destinations: destinations,
                selected: selectedIndex,
                onSelect: onSelect,
                footer: footer,
              ),
              Expanded(child: SizedPane(child: body)),
            ],
          ),
        );
      case LayoutSize.expanded:
        return ColoredBox(
          color: c.background,
          child: Row(
            children: [
              _Sidebar(
                title: appTitle,
                destinations: destinations,
                selected: selectedIndex,
                onSelect: onSelect,
                footer: footer,
              ),
              Expanded(child: SizedPane(child: body)),
            ],
          ),
        );
    }
  }
}

class _FloatingTabBar extends StatelessWidget {
  const _FloatingTabBar({
    required this.destinations,
    required this.selected,
    required this.onSelect,
  });
  final List<NavDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final width = (MediaQuery.sizeOf(context).width - 32).clamp(
      0.0,
      90.0 * destinations.length + 16,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        width: width,
        height: AdaptiveNavScaffold.tabBarHeight,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            shadows: [
              BoxShadow(
                color: c.isDark
                    ? const Color(0x59000000)
                    : const Color(0x1A000000),
                blurRadius: 28,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: GlassMaterial(
            shape: const StadiumBorder(side: BorderSide.none),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Expanded(
                      child: _TabItem(
                        destination: destinations[i],
                        selected: i == selected,
                        index: i,
                        count: destinations.length,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.index,
    required this.count,
  });
  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.tint : c.secondaryLabel;
    final dur = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Pressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: '${destination.label}, tab ${index + 1} of $count',
      excludeSemantics: true,
      borderRadius: 100,
      hoverFill: false,
      child: AnimatedContainer(
        duration: dur,
        curve: Curves.easeOutCubic,
        decoration: ShapeDecoration(
          color: selected
              ? c.tint.withValues(alpha: c.isDark ? 0.22 : 0.12)
              : const Color(0x00000000),
          shape: const StadiumBorder(),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? destination.selectedIcon : destination.icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 2),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.2),
              style: context.text.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.destinations,
    required this.selected,
    required this.onSelect,
    required this.footer,
  });
  final List<NavDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;
  final List<({IconData icon, String label, VoidCallback onTap})> footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(IconData icon, String label, bool sel, VoidCallback onTap) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Pressable(
            onPressed: onTap,
            selected: sel,
            semanticLabel: label,
            excludeSemantics: true,
            borderRadius: 14,
            child: SizedBox(
              width: 68,
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: sel ? c.tint : c.secondaryLabel),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: context.text.caption.copyWith(
                      color: sel ? c.tint : c.secondaryLabel,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    return GlassMaterial(
      kind: GlassKind.sidebar,
      edge: false,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 84,
          child: Column(
            children: [
              const SizedBox(height: AppSpace.md),
              for (var i = 0; i < destinations.length; i++)
                item(
                  i == selected
                      ? destinations[i].selectedIcon
                      : destinations[i].icon,
                  destinations[i].label,
                  i == selected,
                  () => onSelect(i),
                ),
              const Spacer(),
              for (final f in footer) item(f.icon, f.label, false, f.onTap),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.title,
    required this.destinations,
    required this.selected,
    required this.onSelect,
    required this.footer,
  });
  final String title;
  final List<NavDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;
  final List<({IconData icon, String label, VoidCallback onTap})> footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    Widget item(
      IconData icon,
      String label,
      bool sel,
      VoidCallback onTap, {
      String? badge,
    }) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Pressable(
        onPressed: onTap,
        selected: sel,
        semanticLabel: label,
        excludeSemantics: true,
        pressedScale: 0.99,
        borderRadius: 8,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: ShapeDecoration(
            color: sel ? c.tint.withValues(alpha: c.isDark ? 0.3 : 0.16) : null,
            shape: AppRadii.shape(8),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: sel ? c.tint : c.secondaryLabel),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.body.copyWith(
                    fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (badge != null)
                Text(
                  badge,
                  style: context.text.footnote.copyWith(
                    color: c.secondaryLabel,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Row(
      children: [
        GlassMaterial(
          kind: GlassKind.sidebar,
          edge: false,
          child: SafeArea(
            right: false,
            child: SizedBox(
              width: 248,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                    child: Semantics(
                      header: true,
                      child: Text(title, style: context.text.title3),
                    ),
                  ),
                  for (var i = 0; i < destinations.length; i++)
                    item(
                      i == selected
                          ? destinations[i].selectedIcon
                          : destinations[i].icon,
                      destinations[i].label,
                      i == selected,
                      () => onSelect(i),
                      badge: destinations[i].badge,
                    ),
                  const Spacer(),
                  for (final f in footer) item(f.icon, f.label, false, f.onTap),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          width: hairline,
          child: ColoredBox(color: c.separator),
        ),
      ],
    );
  }
}
