import 'package:flutter/widgets.dart';

import 'ambient_builder.dart';
import 'app_animations.dart';

/// Gently bobs [child] back and forth forever — the design's idle
/// float (the orb, empty-state art, the weather pill).
///
/// [amplitude] is the peak travel in logical pixels; [axis] chooses
/// the direction (vertical by default).
///
/// ```dart
/// FloatAnimation(child: orb);
/// FloatAnimation(amplitude: 8, axis: Axis.horizontal, child: badge);
/// ```
class FloatAnimation extends StatelessWidget {
  const FloatAnimation({
    super.key,
    required this.child,
    this.amplitude = 5,
    this.axis = Axis.vertical,
    this.duration = AppAnimations.orbFloat,
    this.enabled = true,
  });

  final Widget child;

  /// Peak travel distance from centre, in logical pixels.
  final double amplitude;

  final Axis axis;
  final Duration duration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AmbientBuilder(
      duration: duration,
      enabled: enabled,
      child: child,
      builder: (_, t, child) {
        // t bounces 0→1→0 (eased); remap to -amplitude … +amplitude.
        final d = (t - 0.5) * 2 * amplitude;
        final offset =
            axis == Axis.vertical ? Offset(0, d) : Offset(d, 0);
        return Transform.translate(offset: offset, child: child);
      },
    );
  }
}
