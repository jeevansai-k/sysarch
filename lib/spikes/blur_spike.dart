// Spike A (plan.md §16, Phase 0): cost of translucent "glass" bars.
//
// Two blurred bars (top nav bar + floating bottom tab bar) over a long,
// lesson-like scroll. integration_test/blur_perf_test.dart scrolls this page
// with blur on and off and records frame timings.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Saturation matrix (Rec. 709 luminance) used to make glass look vivid.
List<double> saturationMatrix(double s) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final i = 1 - s;
  return [
    lr * i + s, lg * i, lb * i, 0, 0, //
    lr * i, lg * i + s, lb * i, 0, 0, //
    lr * i, lg * i, lb * i + s, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}

/// Prototype of the design-system `GlassMaterial` (plan.md §9.5).
class SpikeGlass extends StatelessWidget {
  const SpikeGlass({
    super.key,
    required this.child,
    required this.enabled,
    this.sigma = 24,
    this.shape = const RoundedSuperellipseBorder(),
  });

  final Widget child;
  final bool enabled;
  final double sigma;
  final ShapeBorder shape;

  @override
  Widget build(BuildContext context) {
    final fill = enabled ? const Color(0xB8FFFFFF) : const Color(0xFFFFFFFF);
    final surface = DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: child,
    );
    if (!enabled) return surface;
    return RepaintBoundary(
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ui.ImageFilter.compose(
            outer: ui.ColorFilter.matrix(saturationMatrix(1.8)),
            inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          ),
          child: surface,
        ),
      ),
    );
  }
}

class BlurSpikePage extends StatelessWidget {
  const BlurSpikePage({super.key, required this.blur});

  final bool blur;

  static const _tints = [
    Color(0xFF5856D6),
    Color(0xFF007AFF),
    Color(0xFF30B0C7),
    Color(0xFFFF9500),
  ];

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: const Color(0xFFF2F2F7),
      child: Stack(
        children: [
          ListView.builder(
            key: const ValueKey('blur-spike-list'),
            padding: EdgeInsets.fromLTRB(16, padding.top + 60, 16, 120),
            itemCount: 400,
            itemBuilder: (context, i) {
              if (i % 6 == 0) {
                return Container(
                  height: 180,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: ShapeDecoration(
                    color: _tints[(i ~/ 6) % _tints.length],
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Paragraph $i. Load balancers distribute incoming client '
                  'requests to computing resources such as application '
                  'servers and databases. In each case, the load balancer '
                  'returns the response from the computing resource to the '
                  'appropriate client.',
                  style: const TextStyle(
                    fontSize: 17,
                    height: 27 / 17,
                    color: Color(0xFF000000),
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SpikeGlass(
              enabled: blur,
              shape: const RoundedSuperellipseBorder(),
              child: SizedBox(
                height: padding.top + 52,
                child: const Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text(
                      'Load balancer',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: padding.bottom + 16,
            child: SpikeGlass(
              enabled: blur,
              shape: const StadiumBorder(),
              child: const SizedBox(
                height: 62,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text('Today'),
                    Text('Learn'),
                    Text('Review'),
                    Text('Practice'),
                    Text('Saved'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
