import 'package:flutter/material.dart';

import 'app_animations.dart';

/// Shared engine for **ambient, looping** animations (float, pulse,
/// glow, ripple). It owns a single repeating [AnimationController],
/// applies a [curve], and hands the eased 0→1 value to [builder].
///
/// Centralising this here means none of the public animation widgets
/// re-implement controller lifecycle or reduced-motion handling.
///
/// Performance:
///  * The [child] is passed straight through to the [AnimatedBuilder]
///    so it is built once and never rebuilt per frame.
///  * When motion is disabled (via [enabled] or the platform's
///    reduced-motion setting) the controller is stopped and the
///    [child] is returned untouched — zero per-frame cost.
class AmbientBuilder extends StatefulWidget {
  const AmbientBuilder({
    super.key,
    required this.duration,
    required this.builder,
    this.child,
    this.reverse = true,
    this.curve = AppAnimations.ambient,
    this.enabled = true,
  });

  /// Length of one loop (one direction when [reverse] is true).
  final Duration duration;

  /// Builds a frame from the eased loop value `t` (0→1, bouncing back
  /// to 0 when [reverse]). Receives the pass-through [child].
  final Widget Function(BuildContext context, double t, Widget? child) builder;

  /// Rebuilt-once content threaded to [builder].
  final Widget? child;

  /// Ping-pong the loop (0→1→0). When false it ramps 0→1 and resets.
  final bool reverse;

  /// Curve applied to the raw controller value each frame.
  final Curve curve;

  /// Master switch; when false the animation is inert.
  final bool enabled;

  @override
  State<AmbientBuilder> createState() => _AmbientBuilderState();
}

class _AmbientBuilderState extends State<AmbientBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AmbientBuilder old) {
    super.didUpdateWidget(old);
    if (old.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (old.enabled != widget.enabled || old.reverse != widget.reverse) {
      _sync();
    }
  }

  /// Starts or stops the loop based on [widget.enabled] and the
  /// platform reduced-motion preference.
  void _sync() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final shouldRun = widget.enabled && !reduceMotion;
    if (shouldRun) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: widget.reverse);
      }
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!widget.enabled || reduceMotion) {
      return widget.child ?? const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) =>
          widget.builder(context, widget.curve.transform(_controller.value), child),
    );
  }
}
