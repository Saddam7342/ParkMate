import 'package:flutter/widgets.dart';

import 'app_animations.dart';
import 'entrance_builder.dart';

/// Fades [child] in once on mount.
///
/// ```dart
/// FadeInAnimation(child: MyCard());
/// FadeInAnimation(delay: Duration(milliseconds: 80), child: row); // stagger
/// ```
class FadeInAnimation extends StatelessWidget {
  const FadeInAnimation({
    super.key,
    required this.child,
    this.duration = AppAnimations.medium,
    this.delay = Duration.zero,
    this.curve = AppAnimations.ease,
    this.enabled = true,
  });

  final Widget child;
  final Duration duration;

  /// Delay before fading in — handy for staggering list items.
  final Duration delay;

  final Curve curve;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return EntranceBuilder(
      duration: duration,
      delay: delay,
      curve: curve,
      enabled: enabled,
      builder: (_, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
