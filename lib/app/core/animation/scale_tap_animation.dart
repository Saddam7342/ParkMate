import 'package:flutter/widgets.dart';

import 'app_animations.dart';

/// Wraps [child] in a tap target that springs inward on press and
/// back on release — the universal tactile feedback of the design
/// (buttons, cards, chips, nav items).
///
/// Unlike the ambient animations this is interaction-driven, so it
/// stays responsive even under reduced motion (the scale settles
/// quickly rather than looping).
///
/// ```dart
/// ScaleTapAnimation(onTap: save, child: PrimaryButton());
/// ScaleTapAnimation(pressedScale: .88, onTap: open, child: iconBtn); // icon
/// ```
class ScaleTapAnimation extends StatefulWidget {
  const ScaleTapAnimation({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.96,
    this.duration = AppAnimations.press,
    this.curve = AppAnimations.spring,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Scale while pressed (icon buttons go deeper, ~0.88).
  final double pressedScale;

  final Duration duration;
  final Curve curve;

  /// When false, presses pass through with no scale feedback.
  final bool enabled;

  @override
  State<ScaleTapAnimation> createState() => _ScaleTapAnimationState();
}

class _ScaleTapAnimationState extends State<ScaleTapAnimation> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: widget.child,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: widget.duration,
        curve: widget.curve,
        child: widget.child,
      ),
    );
  }
}
