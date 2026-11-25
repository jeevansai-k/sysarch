import 'dart:math' as math;

import 'package:flutter/physics.dart';

/// An Apple-style spring, described by damping ratio and response
/// (plan.md §9.6).
///
/// Apple tunes springs by:
/// * [dampingRatio]: 1.0 = critically damped (no overshoot), < 1 = bounce.
/// * [response]: roughly how fast the value reaches its target, in seconds.
///   This is not a duration; settle time emerges from the physics.
///
/// Converted to Flutter's mass/stiffness/damping with mass = 1:
/// `stiffness = (2π / response)²`, `damping = 4π · dampingRatio / response`.
class AppSpring {
  const AppSpring({required this.dampingRatio, required this.response})
    : assert(dampingRatio > 0),
      assert(response > 0);

  final double dampingRatio;
  final double response;

  /// Most UI: reveal answer, list insert, palette.
  static const standard = AppSpring(dampingRatio: 1.0, response: 0.35);

  /// Press release, toggles, bookmark state.
  static const quick = AppSpring(dampingRatio: 1.0, response: 0.25);

  /// Image viewer return, card re-centering.
  static const move = AppSpring(dampingRatio: 1.0, response: 0.40);

  /// Sheets and detents after a drag.
  static const sheet = AppSpring(dampingRatio: 0.8, response: 0.30);

  /// Fling-off and swipe commits. Bounce only after a flick.
  static const momentum = AppSpring(dampingRatio: 0.8, response: 0.40);

  double get stiffness {
    final omega = 2 * math.pi / response;
    return omega * omega;
  }

  double get damping => 4 * math.pi * dampingRatio / response;

  SpringDescription get description =>
      SpringDescription(mass: 1, stiffness: stiffness, damping: damping);

  /// A simulation from [from] to [to] that starts with [velocity] (units/s).
  ///
  /// Always pass the current on-screen value as [from] so interrupted
  /// animations continue without a jump.
  SpringSimulation simulate({
    required double from,
    required double to,
    double velocity = 0,
  }) {
    return SpringSimulation(
      description,
      from,
      to,
      velocity,
      tolerance: const Tolerance(distance: 0.01, velocity: 0.05),
    );
  }

  @override
  String toString() =>
      'AppSpring(ζ=$dampingRatio, response=${response}s, '
      'k=${stiffness.toStringAsFixed(1)}, c=${damping.toStringAsFixed(1)})';
}

/// Pure gesture math shared by every draggable surface (plan.md §9.1).
abstract final class GesturePhysics {
  /// Apple's normal scroll deceleration rate.
  static const double normalDeceleration = 0.998;

  /// A snappier deceleration rate for small surfaces.
  static const double fastDeceleration = 0.99;

  /// How far a release with [velocity] (px/s) carries the content.
  ///
  /// Apple's projection function (*Designing Fluid Interfaces*):
  /// `(v / 1000) · d / (1 − d)`.
  static double project(
    double velocity, {
    double decelerationRate = normalDeceleration,
  }) {
    assert(decelerationRate > 0 && decelerationRate < 1);
    return (velocity / 1000) * decelerationRate / (1 - decelerationRate);
  }

  /// Progressive resistance past a boundary. [overshoot] is how far past the
  /// bound the pointer is; [dimension] is the size of the dragged surface.
  static double rubberBand(
    double overshoot,
    double dimension, {
    double constant = 0.55,
  }) {
    if (dimension <= 0 || overshoot == 0) return 0;
    return (overshoot * dimension * constant) /
        (dimension + constant * overshoot.abs());
  }

  /// Applies [rubberBand] to [value] outside `[min, max]`.
  static double clampWithRubberBand(
    double value, {
    required double min,
    required double max,
    required double dimension,
  }) {
    if (value < min) return min - rubberBand(min - value, dimension);
    if (value > max) return max + rubberBand(value - max, dimension);
    return value;
  }

  /// The snap point nearest to [value].
  static double nearest(double value, Iterable<double> points) {
    assert(points.isNotEmpty);
    var best = points.first;
    for (final p in points) {
      if ((p - value).abs() < (best - value).abs()) best = p;
    }
    return best;
  }

  /// Velocity normalized by the remaining distance, for APIs that animate a
  /// 0→1 progress value: `v / (target − current)`.
  static double relativeVelocity(
    double velocity, {
    required double current,
    required double target,
  }) {
    final distance = target - current;
    if (distance.abs() < 1e-6) return 0;
    return velocity / distance;
  }
}
