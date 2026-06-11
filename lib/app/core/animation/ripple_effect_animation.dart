import 'package:flutter/widgets.dart';

import 'ambient_builder.dart';
import 'app_animations.dart';
import '../theme/app_colors.dart';

/// Emits continuously expanding, fading rings — the radar sweep behind
/// the orb and any "scanning / live" affordance.
///
/// [ringCount] staggered rings ripple outward from the centre. Place a
/// [child] (e.g. the orb) and the rings render behind it; or use it
/// standalone as a background pulse.
///
/// Built on [AmbientBuilder], so it inherits reduced-motion handling
/// and is wrapped in a [RepaintBoundary] to isolate its repaints.
///
/// ```dart
/// RippleEffectAnimation(child: orb);
/// RippleEffectAnimation(ringCount: 4, size: 200);
/// ```
class RippleEffectAnimation extends StatelessWidget {
  const RippleEffectAnimation({
    super.key,
    this.child,
    this.color = AppColors.cyan,
    this.ringCount = 3,
    this.strokeWidth = 1.5,
    this.minRadiusFactor = 0.48,
    this.size,
    this.duration = AppAnimations.radar,
    this.enabled = true,
  })  : assert(ringCount >= 1, 'Need at least one ring');

  /// Optional content centred over the rings.
  final Widget? child;

  /// Ring stroke colour (fades as each ring expands).
  final Color color;

  /// Number of concurrently rippling rings.
  final int ringCount;

  final double strokeWidth;

  /// Inner radius the rings start from, as a fraction of half-size.
  final double minRadiusFactor;

  /// Fixed box size. When null the effect fills its parent.
  final double? size;

  final Duration duration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AmbientBuilder(
        duration: duration,
        reverse: false,
        curve: Curves.linear,
        enabled: enabled,
        child: child,
        builder: (_, t, child) {
          return CustomPaint(
            size: size != null ? Size.square(size!) : Size.infinite,
            painter: _RipplePainter(
              progress: t,
              color: color,
              ringCount: ringCount,
              strokeWidth: strokeWidth,
              minRadiusFactor: minRadiusFactor,
            ),
            child: child == null ? null : Center(child: child),
          );
        },
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({
    required this.progress,
    required this.color,
    required this.ringCount,
    required this.strokeWidth,
    required this.minRadiusFactor,
  });

  final double progress;
  final Color color;
  final int ringCount;
  final double strokeWidth;
  final double minRadiusFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    final minR = maxR * minRadiusFactor;

    for (var i = 0; i < ringCount; i++) {
      final phase = (progress + i / ringCount) % 1.0;
      final eased = AppAnimations.ease.transform(phase);
      final radius = minR + (maxR - minR) * eased;
      // Quick fade-in, long fade-out over the ring's life.
      final opacity =
          (phase < 0.18 ? phase / 0.18 : 1 - phase).clamp(0.0, 1.0);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color.withValues(alpha: 0.45 * opacity);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.ringCount != ringCount;
}
