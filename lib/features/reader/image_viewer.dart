import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../design/components/pressable.dart';
import '../../design/motion/app_motion.dart';
import '../../design/theme/app_theme.dart';
import '../../domain/models/blocks.dart';
import '../../domain/models/content.dart';

/// Opens the full-screen viewer for a figure.
Future<void> openImageViewer(
  BuildContext context,
  FigureBlock figure,
  ImageMeta image,
  String heroTag, {
  Future<void> Function()? onAddToNotes,
}) {
  final reduce = context.reduceMotion;
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: false,
      transitionDuration: Duration(milliseconds: reduce ? 150 : 300),
      reverseTransitionDuration: Duration(milliseconds: reduce ? 150 : 260),
      pageBuilder: (_, _, _) => ImageViewer(
        figure: figure,
        image: image,
        heroTag: reduce ? null : heroTag,
        onAddToNotes: onAddToNotes,
      ),
      transitionsBuilder: (_, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
    ),
  );
}

/// Zoomable image (pinch, double-tap) with drag-to-dismiss that follows the
/// finger, projects the release and springs back or dismisses
/// (plan.md §11 Image viewer).
class ImageViewer extends StatefulWidget {
  const ImageViewer({
    super.key,
    required this.figure,
    required this.image,
    this.heroTag,
    this.onAddToNotes,
  });
  final FigureBlock figure;
  final ImageMeta image;
  final String? heroTag;

  /// Saves this figure into Notes (shown as a button when set).
  final Future<void> Function()? onAddToNotes;

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer>
    with TickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _dragY = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  Animation<Matrix4>? _zoomAnim;
  Offset _doubleTapAt = Offset.zero;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(() {
      final z = _transform.value.getMaxScaleOnAxis() > 1.01;
      if (z != _zoomed) setState(() => _zoomed = z);
    });
    _zoom.addListener(() {
      if (_zoomAnim != null) _transform.value = _zoomAnim!.value;
    });
  }

  @override
  void dispose() {
    _transform.dispose();
    _dragY.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  void _toggleZoom() {
    final target = _zoomed
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translateByDouble(
              -_doubleTapAt.dx * 1.5,
              -_doubleTapAt.dy * 1.5,
              0,
              1,
            )
            ..scaleByDouble(2.5, 2.5, 1, 1));
    _zoomAnim = Matrix4Tween(
      begin: _transform.value,
      end: target,
    ).animate(CurvedAnimation(parent: _zoom, curve: Curves.easeOutCubic));
    _zoom.forward(from: 0);
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_zoomed) return;
    _dragY.stop();
    _dragY.value += d.delta.dy;
  }

  void _onDragEnd(DragEndDetails d) {
    if (_zoomed) return;
    final v = d.velocity.pixelsPerSecond.dy;
    final projected = _dragY.value + GesturePhysics.project(v);
    final h = MediaQuery.sizeOf(context).height;
    if (projected.abs() > h * 0.22) {
      _close();
    } else if (context.reduceMotion) {
      _dragY.animateTo(0, duration: const Duration(milliseconds: 150));
    } else {
      _dragY.animateWith(
        AppSpring.move.simulate(from: _dragY.value, to: 0, velocity: v),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final img = Image.asset(
      widget.image.assetPath,
      fit: BoxFit.contain,
      semanticLabel: widget.figure.alt,
    );
    final picture = ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: AspectRatio(aspectRatio: widget.image.aspectRatio, child: img),
    );
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      child: Focus(
        autofocus: true,
        child: AnimatedBuilder(
          animation: _dragY,
          builder: (context, child) {
            final progress = (_dragY.value.abs() / (h * 0.5)).clamp(0.0, 1.0);
            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: Color.fromRGBO(0, 0, 0, 0.92 * (1 - progress)),
                  ),
                ),
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(0, _dragY.value),
                    child: Transform.scale(
                      scale: 1 - progress * 0.15,
                      child: child,
                    ),
                  ),
                ),
              ],
            );
          },
          child: GestureDetector(
            onVerticalDragUpdate: _zoomed ? null : _onDragUpdate,
            onVerticalDragEnd: _zoomed ? null : _onDragEnd,
            onDoubleTapDown: (d) => _doubleTapAt = d.localPosition,
            onDoubleTap: _toggleZoom,
            child: InteractiveViewer(
              transformationController: _transform,
              minScale: 1,
              maxScale: 5,
              panEnabled: _zoomed,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: widget.heroTag == null
                      ? picture
                      : Hero(tag: widget.heroTag!, child: picture),
                ),
              ),
            ),
          ),
        ),
      ),
    ).withChrome(
      context,
      onClose: _close,
      onAddToNotes: widget.onAddToNotes,
      caption: [
        widget.figure.caption,
        if (widget.figure.sourceTitle != null)
          'Source: ${widget.figure.sourceTitle}',
      ].whereType<String>().join('\n'),
    );
  }
}

extension on Widget {
  Widget withChrome(
    BuildContext context, {
    required VoidCallback onClose,
    required String caption,
    Future<void> Function()? onAddToNotes,
  }) {
    final pad = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned.fill(child: this),
        Positioned(
          top: pad.top + 8,
          left: 12,
          child: Pressable(
            onPressed: onClose,
            semanticLabel: 'Close image',
            excludeSemantics: true,
            borderRadius: 22,
            hoverFill: false,
            child: const DecoratedBox(
              decoration: ShapeDecoration(
                color: Color(0x66000000),
                shape: CircleBorder(),
              ),
              child: SizedBox.square(
                dimension: 40,
                child: Icon(
                  CupertinoIcons.xmark,
                  size: 18,
                  color: Color(0xFFFFFFFF),
                ),
              ),
            ),
          ),
        ),
        if (onAddToNotes != null)
          Positioned(
            top: pad.top + 8,
            right: 12,
            child: _SaveToNotesButton(onSave: onAddToNotes),
          ),
        if (caption.isNotEmpty)
          Positioned(
            left: 20,
            right: 20,
            bottom: pad.bottom + 16,
            child: IgnorePointer(
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: context.text.footnote.copyWith(
                  color: const Color(0xDDFFFFFF),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Add to Notes" pill over the image; turns into "Saved" once done.
class _SaveToNotesButton extends StatefulWidget {
  const _SaveToNotesButton({required this.onSave});
  final Future<void> Function() onSave;
  @override
  State<_SaveToNotesButton> createState() => _SaveToNotesButtonState();
}

class _SaveToNotesButtonState extends State<_SaveToNotesButton> {
  bool _busy = false;
  bool _saved = false;

  Future<void> _save() async {
    if (_busy || _saved) return;
    setState(() => _busy = true);
    try {
      await widget.onSave();
      if (mounted) setState(() => _saved = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    final label = _saved ? 'Saved to Notes' : 'Add to Notes';
    return Pressable(
      onPressed: _saved ? null : _save,
      semanticLabel: label,
      excludeSemantics: true,
      borderRadius: 22,
      hoverFill: false,
      child: DecoratedBox(
        // Opaque enough to stay readable over a white diagram.
        decoration: const ShapeDecoration(
          color: Color(0xB3000000),
          shape: StadiumBorder(),
        ),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _saved
                      ? CupertinoIcons.checkmark_alt
                      : CupertinoIcons.square_pencil,
                  size: 17,
                  color: white,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: context.text.subheadline.copyWith(
                    color: white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
