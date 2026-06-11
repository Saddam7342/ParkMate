import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Smoothly rotates [child] to track a target [angle] (radians),
/// always taking the **shortest path** so a compass needle never
/// spins the long way round as the heading crosses 0°/360°.
///
/// Feed it a live bearing and it eases toward each new value; ideal
/// for the Find-Vehicle compass needle and dial.
///
/// ```dart
/// CompassRotationAnimation(
///   angle: bearingRadians,          // updated from sensor stream
///   child: NeedleGraphic(),
/// );
/// ```
class CompassRotationAnimation extends StatefulWidget {
  const CompassRotationAnimation({
    super.key,
    required this.angle,
    required this.child,
    this.duration = const Duration(milliseconds: 120),
    this.curve = Curves.linear,
    this.alignment = Alignment.center,
  });

  /// Target rotation in radians.
  final double angle;

  final Widget child;

  /// Time to ease from the current angle to a new [angle].
  final Duration duration;

  final Curve curve;
  final Alignment alignment;

  @override
  State<CompassRotationAnimation> createState() =>
      _CompassRotationAnimationState();
}

class _CompassRotationAnimationState extends State<CompassRotationAnimation> {
  /// Continuous, unwrapped rotation in turns (1.0 == 2π). Kept
  /// continuous so [AnimatedRotation] eases the short way each update.
  late double _turns;
  late double _lastAngle;

  @override
  void initState() {
    super.initState();
    _lastAngle = widget.angle;
    _turns = widget.angle / (2 * math.pi);
  }

  @override
  void didUpdateWidget(CompassRotationAnimation old) {
    super.didUpdateWidget(old);
    if (widget.angle != _lastAngle) {
      // Shortest signed delta in (-π, π], then accumulate.
      final raw = widget.angle - _lastAngle;
      final delta = math.atan2(math.sin(raw), math.cos(raw));
      _turns += delta / (2 * math.pi);
      _lastAngle = widget.angle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedRotation(
      turns: _turns,
      duration: reduceMotion ? Duration.zero : widget.duration,
      curve: widget.curve,
      alignment: widget.alignment,
      child: widget.child,
    );
  }
}
