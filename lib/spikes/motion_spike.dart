// Spike D (plan.md §16, Phase 0): interactive prototypes for the three
// gesture surfaces that matter most. Tune AppSpring values here on a real
// phone/trackpad before Phase 2 turns them into design-system components.
//
// Each prototype follows the apple-design rules:
// * 1:1 tracking that keeps the grab offset,
// * interruptible (grabbing mid-animation starts from the on-screen value),
// * release velocity handed to the spring,
// * target chosen from the momentum-projected endpoint,
// * rubber-banding past bounds,
// * reduced motion → short ease-out, no overshoot.

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../design/motion/app_motion.dart';

/// Runs [spring] on [controller] from its current value, or a short
/// non-bouncy ease when reduced motion is on.
TickerFuture _springTo(
  BuildContext context,
  AnimationController controller,
  double target, {
  required AppSpring spring,
  double velocity = 0,
}) {
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
    return controller.animateTo(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }
  return controller.animateWith(
    spring.simulate(from: controller.value, to: target, velocity: velocity),
  );
}

enum SwipeOutcome { again, good }

// ---------------------------------------------------------------------------
// Review card swipe
// ---------------------------------------------------------------------------

class SwipeCardDemo extends StatefulWidget {
  const SwipeCardDemo({super.key, this.onCommit});

  final ValueChanged<SwipeOutcome>? onCommit;

  /// Fraction of the card width the projected endpoint must pass to commit.
  static const commitFraction = 0.35;

  /// Fraction of the width after which the card starts to resist.
  static const resistFraction = 0.45;

  @override
  State<SwipeCardDemo> createState() => SwipeCardDemoState();
}

@visibleForTesting
class SwipeCardDemoState extends State<SwipeCardDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(
    vsync: this,
  );
  double _raw = 0;
  double _width = 1;
  bool _pastThreshold = false;
  SwipeOutcome? lastOutcome;

  double get offset => _x.value;

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _onStart(DragStartDetails _) {
    _x.stop(); // interrupt: keep the presentation value
    _raw = _x.value;
  }

  void _onUpdate(DragUpdateDetails d) {
    _raw += d.primaryDelta ?? 0;
    final limit = _width * SwipeCardDemo.resistFraction;
    _x.value = GesturePhysics.clampWithRubberBand(
      _raw,
      min: -limit,
      max: limit,
      dimension: _width,
    );
    final past = _raw.abs() > _width * SwipeCardDemo.commitFraction;
    if (past != _pastThreshold) {
      _pastThreshold = past;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _onEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    final projected =
        _x.value +
        GesturePhysics.project(
          v,
          decelerationRate: GesturePhysics.fastDeceleration,
        );
    _pastThreshold = false;
    if (projected.abs() > _width * SwipeCardDemo.commitFraction) {
      _commit(projected > 0 ? SwipeOutcome.good : SwipeOutcome.again, v);
    } else {
      unawaited(
        _springTo(
          context,
          _x,
          0,
          spring: v.abs() > 300 ? AppSpring.momentum : AppSpring.standard,
          velocity: v,
        ),
      );
    }
  }

  Future<void> _commit(SwipeOutcome outcome, [double velocity = 0]) async {
    final dir = outcome == SwipeOutcome.good ? 1.0 : -1.0;
    unawaited(HapticFeedback.lightImpact());
    await _springTo(
      context,
      _x,
      dir * _width * 1.4,
      spring: AppSpring.momentum,
      velocity: velocity,
    ).orCancel.catchError((_) {});
    if (!mounted) return;
    setState(() => lastOutcome = outcome);
    widget.onCommit?.call(outcome);
    _x.value = 0; // next card
    _raw = 0;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth.clamp(1, double.infinity);
        return Semantics(
          customSemanticsActions: {
            const CustomSemanticsAction(label: 'Again'): () =>
                _commit(SwipeOutcome.again),
            const CustomSemanticsAction(label: 'Good'): () =>
                _commit(SwipeOutcome.good),
          },
          child: GestureDetector(
            key: const ValueKey('swipe-card'),
            onHorizontalDragStart: _onStart,
            onHorizontalDragUpdate: _onUpdate,
            onHorizontalDragEnd: _onEnd,
            child: AnimatedBuilder(
              animation: _x,
              builder: (context, _) {
                final t = _x.value / (_width * SwipeCardDemo.commitFraction);
                return Transform.translate(
                  offset: Offset(_x.value, 0),
                  child: Transform.rotate(
                    angle: _x.value / _width * 0.14,
                    child: _SpikeCard(
                      goodOpacity: t.clamp(0, 1).toDouble(),
                      againOpacity: (-t).clamp(0, 1).toDouble(),
                      footer: lastOutcome == null
                          ? 'Swipe right = Good, left = Again'
                          : 'Last: ${lastOutcome!.name}',
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _SpikeCard extends StatelessWidget {
  const _SpikeCard({
    required this.goodOpacity,
    required this.againOpacity,
    required this.footer,
  });

  final double goodOpacity;
  final double againOpacity;
  final String footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      padding: const EdgeInsets.all(24),
      decoration: ShapeDecoration(
        color: const Color(0xFFFFFFFF),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Text(
            'Layer 7 load balancing\n\nWhat does a layer 7 load balancer '
            'look at to decide where to route a request?',
            style: TextStyle(fontSize: 20, color: Color(0xFF000000)),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Text(
              footer,
              style: const TextStyle(fontSize: 13, color: Color(0x993C3C43)),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Opacity(
              opacity: goodOpacity,
              child: const Text(
                '✓ Good',
                style: TextStyle(fontSize: 17, color: Color(0xFF248A3D)),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Opacity(
              opacity: againOpacity,
              child: const Text(
                '↺ Again',
                style: TextStyle(fontSize: 17, color: Color(0xFFD70015)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sheet with detents
// ---------------------------------------------------------------------------

class DetentSheetDemo extends StatefulWidget {
  const DetentSheetDemo({super.key});

  /// Top-edge positions as a fraction of the available height.
  static const detents = [0.08, 0.5, 0.86];

  @override
  State<DetentSheetDemo> createState() => DetentSheetDemoState();
}

@visibleForTesting
class DetentSheetDemoState extends State<DetentSheetDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _top = AnimationController.unbounded(
    vsync: this,
  );
  double _height = 1;
  double _raw = 0;
  bool _initialized = false;

  double get top => _top.value;

  @override
  void dispose() {
    _top.dispose();
    super.dispose();
  }

  List<double> get _points => [
    for (final f in DetentSheetDemo.detents) f * _height,
  ];

  void _onStart(DragStartDetails _) {
    _top.stop();
    _raw = _top.value;
  }

  void _onUpdate(DragUpdateDetails d) {
    _raw += d.primaryDelta ?? 0;
    _top.value = GesturePhysics.clampWithRubberBand(
      _raw,
      min: _points.first,
      max: _points.last,
      dimension: _height,
    );
  }

  void _onEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    final projected = _top.value + GesturePhysics.project(v);
    final target = GesturePhysics.nearest(projected, _points);
    unawaited(
      _springTo(context, _top, target, spring: AppSpring.sheet, velocity: v),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _height = constraints.maxHeight;
        if (!_initialized) {
          _initialized = true;
          _top.value = _points[1];
        }
        return Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFFF2F2F7))),
            AnimatedBuilder(
              animation: _top,
              builder: (context, child) => Positioned(
                left: 0,
                right: 0,
                top: _top.value,
                height: _height,
                child: child!,
              ),
              child: GestureDetector(
                key: const ValueKey('sheet'),
                onVerticalDragStart: _onStart,
                onVerticalDragUpdate: _onUpdate,
                onVerticalDragEnd: _onEnd,
                child: const DecoratedBox(
                  decoration: ShapeDecoration(
                    color: Color(0xFFFFFFFF),
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    shadows: [
                      BoxShadow(color: Color(0x1F000000), blurRadius: 24),
                    ],
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 36,
                            height: 5,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: Color(0x4D3C3C43),
                                shape: StadiumBorder(),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Note — Load balancer › Layer 7',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF000000),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Image viewer drag-to-dismiss
// ---------------------------------------------------------------------------

class ImageDismissDemo extends StatefulWidget {
  const ImageDismissDemo({super.key});

  /// Fraction of the height the projected endpoint must pass to dismiss.
  static const dismissFraction = 0.25;

  @override
  State<ImageDismissDemo> createState() => ImageDismissDemoState();
}

@visibleForTesting
class ImageDismissDemoState extends State<ImageDismissDemo>
    with TickerProviderStateMixin {
  // Independent X and Y springs (2D motion decomposed).
  late final AnimationController _x = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _y = AnimationController.unbounded(
    vsync: this,
  );
  late final Listenable _xy = Listenable.merge([_x, _y]);
  double _height = 1;
  bool dismissed = false;

  @override
  void dispose() {
    _x.dispose();
    _y.dispose();
    super.dispose();
  }

  void _onStart(DragStartDetails _) {
    _x.stop();
    _y.stop();
  }

  void _onUpdate(DragUpdateDetails d) {
    _x.value += d.delta.dx;
    _y.value += d.delta.dy;
  }

  Future<void> _onEnd(DragEndDetails d) async {
    final v = d.velocity.pixelsPerSecond;
    final projectedY = _y.value + GesturePhysics.project(v.dy);
    if (projectedY.abs() > _height * ImageDismissDemo.dismissFraction) {
      final dir = projectedY.sign;
      unawaited(
        _springTo(
          context,
          _x,
          _x.value,
          spring: AppSpring.move,
          velocity: v.dx,
        ),
      );
      await _springTo(
        context,
        _y,
        dir * _height,
        spring: AppSpring.move,
        velocity: v.dy,
      ).orCancel.catchError((_) {});
      if (mounted) setState(() => dismissed = true);
    } else {
      unawaited(
        _springTo(context, _x, 0, spring: AppSpring.move, velocity: v.dx),
      );
      unawaited(
        _springTo(context, _y, 0, spring: AppSpring.move, velocity: v.dy),
      );
    }
  }

  void _reset() {
    _x.value = 0;
    _y.value = 0;
    setState(() => dismissed = false);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _height = constraints.maxHeight;
        if (dismissed) {
          return GestureDetector(
            onTap: _reset,
            child: const Center(
              child: Text(
                'Dismissed — tap to reset',
                style: TextStyle(fontSize: 17, color: Color(0xFF000000)),
              ),
            ),
          );
        }
        return AnimatedBuilder(
          animation: _xy,
          builder: (context, child) {
            final progress = (_y.value.abs() / (_height * 0.5)).clamp(0.0, 1.0);
            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: Color.fromRGBO(0, 0, 0, 1 - progress * 0.9),
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(_x.value, _y.value),
                    child: Transform.scale(
                      scale: 1 - progress * 0.2,
                      child: child,
                    ),
                  ),
                ),
              ],
            );
          },
          child: GestureDetector(
            key: const ValueKey('image'),
            onPanStart: _onStart,
            onPanUpdate: _onUpdate,
            onPanEnd: _onEnd,
            child: Semantics(
              image: true,
              label: 'Diagram placeholder',
              child: Container(
                width: 300,
                height: 200,
                decoration: ShapeDecoration(
                  color: const Color(0xFF5856D6),
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
