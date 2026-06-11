import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'ambient_builder.dart';
import 'app_animations.dart';

/// Rhythmically scales and/or fades [child] — a breathing pulse used
/// for live indicators and attention cues (the status dot, the orb's
/// resting energy).
///
/// Animates [minScale]→[maxScale] and [minOpacity]→[maxOpacity] in
/// lockstep. Leave the scale range at 1.0 for a pure opacity pulse,
/// or the opacity range at 1.0 for a pure scale pulse.
///
/// ```dart
/// PulseAnimation(child: dot);                       // subtle breathe
/// PulseAnimation(minOpacity: .45, maxScale: 1, child: liveDot);
/// ```
class PulseAnimation extends StatelessWidget {
  const PulseAnimation({
    super.key,
    required this.child,
    this.minScale = 1.0,
    this.maxScale = 1.04,
    this.minOpacity = 1.0,
    this.maxOpacity = 1.0,
    this.duration = AppAnimations.dotPulse,
    this.enabled = true,
  });

  final Widget child;

  final double minScale;
  final double maxScale;
  final double minOpacity;
  final double maxOpacity;

  final Duration duration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AmbientBuilder(
      duration: duration,
      enabled: enabled,
      child: child,
      builder: (_, t, child) {
        final scale = lerpDouble(minScale, maxScale, t)!;
        final opacity = lerpDouble(minOpacity, maxOpacity, t)!;
        Widget result = child!;
        if (minOpacity != 1.0 || maxOpacity != 1.0) {
          result = Opacity(opacity: opacity.clamp(0.0, 1.0), child: result);
        }
        if (minScale != 1.0 || maxScale != 1.0) {
          result = Transform.scale(scale: scale, child: result);
        }
        return result;
      },
    );
  }
}
