import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'ambient_builder.dart';
import 'app_animations.dart';

/// Breathes a soft coloured glow around [child] by animating a
/// [BoxShadow]'s blur and opacity — the design's pulsing halos (car
/// glow, success ring, orb aura).
///
/// The glow is painted behind [child]; give it the child's
/// [borderRadius] (or [shape]) so the halo follows the silhouette.
///
/// ```dart
/// GlowAnimation(color: AppColors.success, shape: BoxShape.circle, child: dot);
/// GlowAnimation(color: AppColors.accent, borderRadius: AppRadius.rLg, child: card);
/// ```
class GlowAnimation extends StatelessWidget {
  const GlowAnimation({
    super.key,
    required this.child,
    required this.color,
    this.minBlur = 12,
    this.maxBlur = 28,
    this.spread = 0,
    this.minOpacity = 0.35,
    this.maxOpacity = 0.75,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
    this.duration = AppAnimations.glowPulse,
    this.enabled = true,
  });

  final Widget child;

  /// Base colour of the halo (its opacity is animated).
  final Color color;

  final double minBlur;
  final double maxBlur;
  final double spread;
  final double minOpacity;
  final double maxOpacity;

  /// Halo silhouette. Use [BoxShape.circle] for round subjects.
  final BoxShape shape;

  /// Corner radius when [shape] is rectangular (matches the child).
  final BorderRadius? borderRadius;

  final Duration duration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AmbientBuilder(
        duration: duration,
        enabled: enabled,
        child: child,
        builder: (_, t, child) {
          final blur = lerpDouble(minBlur, maxBlur, t)!;
          final opacity = lerpDouble(minOpacity, maxOpacity, t)!;
          return DecoratedBox(
            decoration: BoxDecoration(
              shape: shape,
              borderRadius: shape == BoxShape.rectangle ? borderRadius : null,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: opacity.clamp(0.0, 1.0)),
                  blurRadius: blur,
                  spreadRadius: spread,
                ),
              ],
            ),
            child: child,
          );
        },
      ),
    );
  }
}
