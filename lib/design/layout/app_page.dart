import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;

import '../components/controls.dart';
import '../materials/glass.dart';
import '../theme/app_theme.dart';
import '../tokens/app_metrics.dart';

/// Horizontal padding that centers content at [maxWidth] on wide screens.
EdgeInsets contentPadding(BuildContext context, {double maxWidth = 720}) {
  final w = MediaQuery.sizeOf(context).width;
  final margin = pageMargin(w);
  final side = w - margin * 2 > maxWidth ? (w - maxWidth) / 2 : margin;
  return EdgeInsets.symmetric(horizontal: side);
}

/// Page with an Apple-style collapsing large title (plan.md §9.5):
/// the bar is transparent while the large title shows and turns into the
/// glass `bar` material with a hairline once content scrolls under it.
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.actions = const [],
    this.largeTitle = true,
    this.controller,
    this.showBack,
    this.onBack,
    this.maxContentWidth = 720,
    this.titleWidget,
    this.selectable = false,
    this.fadeInTitle = false,
    this.contextMenuBuilder,
  });

  final String title;
  final String? subtitle;
  final List<Widget> slivers;
  final List<Widget> actions;
  final bool largeTitle;
  final ScrollController? controller;
  final bool? showBack;
  final VoidCallback? onBack;
  final double maxContentWidth;

  /// Optional custom large-title area (replaces title + subtitle).
  final Widget? titleWidget;

  /// Wrap the content in a SelectionArea (lesson text can be copied).
  final bool selectable;

  /// Custom menu for selected text (only with [selectable]).
  final SelectableRegionContextMenuBuilder? contextMenuBuilder;

  /// Without a large title: fade the bar title in once the page header
  /// has scrolled away (the page shows its own title at the top).
  final bool fadeInTitle;

  static double barHeight(BuildContext context) => context.isDesktop ? 52 : 48;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  ScrollController? _own;
  final _offset = ValueNotifier<double>(0);

  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(AppPage old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onScroll);
      _controller.addListener(_onScroll);
    }
  }

  void _onScroll() {
    if (_controller.hasClients && _controller.positions.length == 1) {
      _offset.value = _controller.offset;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _own?.dispose();
    _offset.dispose();
    super.dispose();
  }

  void _back() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final media = MediaQuery.of(context);
    final bar = AppPage.barHeight(context);
    final top = media.padding.top;
    final canPop = widget.showBack ?? Navigator.of(context).canPop();
    final pad = contentPadding(context, maxWidth: widget.maxContentWidth);
    final threshold = widget.largeTitle ? 36.0 : 4.0;

    final scroll = CustomScrollView(
      controller: _controller,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: top + bar)),
        if (widget.largeTitle)
          SliverPadding(
            padding: pad.copyWith(top: 2, bottom: AppSpace.xs),
            sliver: SliverToBoxAdapter(
              child:
                  widget.titleWidget ??
                  Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.subtitle != null)
                          Text(
                            widget.subtitle!.toUpperCase(),
                            style: t.footnote.copyWith(
                              color: c.secondaryLabel,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Text(widget.title, style: t.largeTitle),
                      ],
                    ),
                  ),
            ),
          ),
        ...widget.slivers,
        SliverToBoxAdapter(
          child: SizedBox(height: media.padding.bottom + AppSpace.xxl),
        ),
      ],
    );

    final barWidget = ValueListenableBuilder<double>(
      valueListenable: _offset,
      builder: (context, offset, _) {
        final scrolled = offset > threshold;
        final titleOpacity = widget.largeTitle
            ? ((offset - 20) / 30).clamp(0.0, 1.0)
            : (widget.fadeInTitle ? ((offset - 50) / 40).clamp(0.0, 1.0) : 1.0);
        final fade = context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 180);
        return SizedBox(
          height: top + bar,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedOpacity(
                opacity: scrolled ? 1 : 0,
                duration: fade,
                child: GlassMaterial(
                  edge: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      height: 1 / media.devicePixelRatio,
                      child: ColoredBox(color: c.separator),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: top,
                  left: canPop ? 4 : pad.left - 8,
                  right: pad.right - 8,
                ),
                child: Row(
                  children: [
                    if (canPop)
                      AppIconButton(
                        icon: CupertinoIcons.chevron_back,
                        label: 'Back',
                        onPressed: _back,
                      ),
                    Expanded(
                      child: Opacity(
                        opacity: titleOpacity,
                        child: ExcludeSemantics(
                          excluding: widget.largeTitle || widget.fadeInTitle,
                          child: Text(
                            widget.title,
                            style: t.headline,
                            textScaler: MediaQuery.textScalerOf(context)
                                .clamp(maxScaleFactor: 1.35),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    if (widget.actions.isEmpty && canPop)
                      const SizedBox(width: AppSpace.hit),
                    ...widget.actions,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    Widget page = Stack(
      children: [
        Positioned.fill(
          child: !widget.selectable
              ? scroll
              : widget.contextMenuBuilder == null
              // Passing null would remove the default menu.
              ? SelectionArea(child: scroll)
              : SelectionArea(
                  contextMenuBuilder: widget.contextMenuBuilder,
                  child: scroll,
                ),
        ),
        Positioned(left: 0, right: 0, top: 0, child: barWidget),
      ],
    );
    if (canPop) {
      page = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _back,
          const SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true):
              _back,
          const SingleActivator(LogicalKeyboardKey.bracketLeft, control: true):
              _back,
        },
        child: page,
      );
    }
    return ColoredBox(color: c.background, child: page);
  }
}

/// Gives its subtree a MediaQuery size equal to the space it actually has,
/// so layout decisions inside panes (split view, sidebar body) use the pane
/// width rather than the window width.
class SizedPane extends StatelessWidget {
  const SizedPane({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        final size = Size(
          constraints.hasBoundedWidth ? constraints.maxWidth : media.size.width,
          constraints.hasBoundedHeight
              ? constraints.maxHeight
              : media.size.height,
        );
        return MediaQuery(
          data: media.copyWith(size: size),
          child: child,
        );
      },
    );
  }
}
