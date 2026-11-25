import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/design/motion/app_motion.dart';

void main() {
  group('AppSpring', () {
    test('converts damping ratio + response to stiffness/damping (§9.6)', () {
      const cases = {
        // token: (stiffness, damping) from plan.md §9.6
        AppSpring.standard: (322.3, 35.9),
        AppSpring.quick: (631.7, 50.3),
        AppSpring.move: (246.7, 31.4),
        AppSpring.sheet: (438.6, 33.5),
        AppSpring.momentum: (246.7, 25.1),
      };
      cases.forEach((spring, expected) {
        expect(spring.stiffness, closeTo(expected.$1, 0.1), reason: '$spring');
        expect(spring.damping, closeTo(expected.$2, 0.1), reason: '$spring');
      });
    });

    test('damping ratio 1.0 is critically damped: c = 2√(k·m)', () {
      final s = AppSpring.standard;
      expect(s.damping, closeTo(2 * math.sqrt(s.stiffness), 1e-9));
    });

    test('critically damped spring never overshoots', () {
      final sim = AppSpring.standard.simulate(from: 0, to: 100);
      for (var t = 0.0; t < 2; t += 0.005) {
        expect(sim.x(t), lessThanOrEqualTo(100.0001));
      }
      expect(sim.isDone(2), isTrue);
    });

    test('under-damped momentum spring overshoots when flicked', () {
      final sim = AppSpring.momentum.simulate(from: 0, to: 100, velocity: 2000);
      var peak = 0.0;
      for (var t = 0.0; t < 2; t += 0.005) {
        peak = math.max(peak, sim.x(t));
      }
      expect(peak, greaterThan(100));
    });

    test('settles within roughly one second for UI springs', () {
      for (final s in [AppSpring.standard, AppSpring.quick, AppSpring.sheet]) {
        expect(s.simulate(from: 0, to: 300).isDone(1.0), isTrue, reason: '$s');
      }
    });

    test('starts from the given current value (interruptible)', () {
      final sim = AppSpring.standard.simulate(from: 42, to: 0, velocity: -10);
      expect(sim.x(0), 42);
      expect(sim.dx(0), closeTo(-10, 1e-9));
    });
  });

  group('GesturePhysics', () {
    test('project uses Apple exponential-decay form', () {
      // 1000 px/s at 0.998 → 0.998/0.002 = 499 px.
      expect(GesturePhysics.project(1000), closeTo(499, 1e-9));
      expect(GesturePhysics.project(-1000), closeTo(-499, 1e-9));
      expect(
        GesturePhysics.project(
          1000,
          decelerationRate: GesturePhysics.fastDeceleration,
        ),
        closeTo(99, 1e-9),
      );
      expect(GesturePhysics.project(0), 0);
    });

    test('rubberBand resists progressively and never exceeds overshoot', () {
      const d = 400.0;
      final a = GesturePhysics.rubberBand(50, d);
      final b = GesturePhysics.rubberBand(100, d);
      final c = GesturePhysics.rubberBand(1000, d);
      expect(a, lessThan(50));
      expect(b, greaterThan(a));
      expect(b - a, lessThan(a)); // diminishing returns
      expect(c, lessThan(d)); // asymptote = dimension
      expect(GesturePhysics.rubberBand(-50, d), closeTo(-a, 1e-9));
      expect(GesturePhysics.rubberBand(50, 0), 0);
    });

    test('clampWithRubberBand is identity inside bounds', () {
      expect(
        GesturePhysics.clampWithRubberBand(
          10,
          min: 0,
          max: 100,
          dimension: 400,
        ),
        10,
      );
      expect(
        GesturePhysics.clampWithRubberBand(
          150,
          min: 0,
          max: 100,
          dimension: 400,
        ),
        allOf(greaterThan(100), lessThan(150)),
      );
      expect(
        GesturePhysics.clampWithRubberBand(
          -50,
          min: 0,
          max: 100,
          dimension: 400,
        ),
        allOf(lessThan(0), greaterThan(-50)),
      );
    });

    test('nearest picks the closest snap point', () {
      expect(GesturePhysics.nearest(260, [0, 200, 600]), 200);
      expect(GesturePhysics.nearest(420, [0, 200, 600]), 600);
    });

    test('relativeVelocity normalizes by remaining distance', () {
      // Apple example: at 50, target 150, finger 50 px/s → 0.5.
      expect(
        GesturePhysics.relativeVelocity(50, current: 50, target: 150),
        0.5,
      );
      expect(GesturePhysics.relativeVelocity(50, current: 1, target: 1), 0);
    });
  });
}
