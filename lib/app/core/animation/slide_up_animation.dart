import 'package:flutter/widgets.dart';

import 'app_animations.dart';
import 'entrance_builder.dart';

/// Slides [child] up into place while fading it in — the design's
/// view-enter feel, reusable on any block.
///
/// [offset] is the starting distance below the resting position (in
/// logical pixels). Set [fade] false for a pure translate.
///
/// ```dart
/// SlideUpAnimation(child: header);
/// SlideUpAnimation(offset: 32, delay: d, child: card); // staggered list
/// ```
class SlideUpAnimation extends StatelessWidget {
  const SlideUpAnimation({
    super.key,
    required this.child,
    this.offset = 24,
    this.duration = AppAnimations.pageTransition,
    this.delay = Duration.zero,
    this.curve = AppAnimations.ease,
    this.fade = true,
    this.enabled = true,
  });

  final Widget child;

  /// Starting vertical distance below the final position.
  final double offset;

  final Duration duration;
  final Duration delay;
  final Curve curve;

  /// Also fade while sliding.
  final bool fade;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return EntranceBuilder(
      duration: duration,
      delay: delay,
      curve: curve,
      enabled: enabled,
      builder: (_, t, child) {
        final moved = Transform.translate(
          offset: Offset(0, (1 - t) * offset),
          child: child,
        );
        return fade ? Opacity(opacity: t, child: moved) : moved;
      },
      child: child,
    );
  }
}
