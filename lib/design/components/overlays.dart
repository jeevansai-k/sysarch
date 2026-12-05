import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../materials/glass.dart';
import '../theme/app_theme.dart';
import '../tokens/app_metrics.dart';
import 'controls.dart';

OverlayEntry? _toast;
Timer? _toastTimer;

/// Brief capsule message at the bottom; announced to screen readers.
/// With [actionLabel] it shows a button (such as Undo) and stays longer.
void showToast(
  BuildContext context,
  String message, {
  IconData? icon,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _toastTimer?.cancel();
  _toast?.remove();
  final colors = context.colors;
  final text = context.text;
  final bottom = MediaQuery.paddingOf(context).bottom + 24;
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 24,
      right: 24,
      bottom: bottom,
      child: IgnorePointer(
        ignoring: onAction == null,
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 12),
                child: child,
              ),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                shadows: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: GlassMaterial(
                kind: GlassKind.popover,
                shape: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18, color: colors.tint),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          message,
                          style: text.subheadline.copyWith(color: colors.label),
                        ),
                      ),
                      if (actionLabel != null && onAction != null) ...[
                        const SizedBox(width: 12),
                        Semantics(
                          button: true,
                          label: actionLabel,
                          excludeSemantics: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              _toastTimer?.cancel();
                              _toast?.remove();
                              _toast = null;
                              onAction();
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 44,
                                minWidth: 44,
                              ),
                              child: Center(
                                child: Text(
                                  actionLabel,
                                  style: text.subheadline.copyWith(
                                    color: colors.tint,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  overlay.insert(entry);
  final view = View.of(context);
  SemanticsService.sendAnnouncement(view, message, Directionality.of(context));
  _toastTimer = Timer(
    Duration(milliseconds: onAction == null ? 2600 : 5000),
    () {
      if (_toast == entry) {
        entry.remove();
        _toast = null;
      }
    },
  );
}

/// Modal panel. Phones: a bottom sheet that slides up and back down.
/// Wider screens: a centered card, or — with [sideSheet] — a full-height
/// sheet that slides in from the trailing edge (where toolbar buttons live)
/// and slides back out the same way (spatial consistency, apple-design §7).
Future<T?> showPanel<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool sideSheet = false,
}) {
  final compact = LayoutSize.fromContext(context) == LayoutSize.compact;
  final side = sideSheet && !compact;
  final reduce = context.reduceMotion;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close $title',
    barrierColor: context.colors.scrim,
    transitionDuration: Duration(
      milliseconds: reduce ? 150 : (side ? 380 : 320),
    ),
    pageBuilder: (ctx, _, _) {
      final c = ctx.colors;
      void close() => Navigator.of(ctx).maybePop();
      final header = Padding(
        padding: EdgeInsets.fromLTRB(20, side ? 12 : 16, side ? 8 : 20, 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: ctx.text.headline),
              ),
            ),
            if (side)
              AppIconButton(
                icon: CupertinoIcons.xmark,
                label: 'Close $title',
                onPressed: close,
              ),
          ],
        ),
      );
      final content = Column(
        mainAxisSize: side ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (compact)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: 36,
                  height: 5,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: c.fillStrong,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
            ),
          header,
          Flexible(child: builder(ctx)),
        ],
      );
      final Widget panel;
      if (side) {
        panel = Padding(
          padding: const EdgeInsets.all(AppSpace.sm),
          child: SizedBox(
            width: 380,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: AppRadii.shape(AppRadii.sheet),
                shadows: [
                  BoxShadow(
                    color: c.shadow,
                    blurRadius: 32,
                    offset: const Offset(-4, 8),
                  ),
                ],
              ),
              child: GlassMaterial(
                kind: GlassKind.popover,
                shape: AppRadii.shape(AppRadii.sheet),
                child: SafeArea(left: false, child: content),
              ),
            ),
          ),
        );
      } else {
        panel = ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: compact ? double.infinity : 460,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
          ),
          child: GlassMaterial(
            kind: GlassKind.popover,
            shape: compact
                ? const RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadii.sheet),
                    ),
                  )
                : AppRadii.shape(AppRadii.card),
            child: SafeArea(top: false, child: content),
          ),
        );
      }
      return CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
        child: Focus(
          autofocus: true,
          child: Padding(
            // Keep text fields in the panel above the on-screen keyboard.
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: SafeArea(
              bottom: false,
              child: Align(
                alignment: side
                    ? AlignmentDirectional.centerEnd
                    : (compact ? Alignment.bottomCenter : Alignment.center),
                child: panel,
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      if (reduce) return FadeTransition(opacity: curved, child: child);
      if (compact || side) {
        final rtl = Directionality.of(ctx) == TextDirection.rtl;
        return SlideTransition(
          position: Tween(
            begin: side ? Offset(rtl ? -1.05 : 1.05, 0) : const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      }
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
