import 'dart:async';

import 'package:flutter/material.dart';

import 'app_animations.dart';

/// Shared engine for **one-shot entrance** animations (fade-in,
/// slide-up). It plays a single 0→1 ramp once on mount — after an
/// optional [delay] — and hands the eased value to [builder].
///
/// Centralising this keeps fade/slide free of duplicated controller
/// and reduced-motion code.
///
/// Reduced motion: the animation is skipped and content is rendered
/// in its **final** state (t = 1). Entrance effects must never leave
/// content hidden.
class EntranceBuilder extends StatefulWidget {
  const EntranceBuilder({
    super.key,
    required this.builder,
    required this.child,
    this.duration = AppAnimations.medium,
    this.delay = Duration.zero,
    this.curve = AppAnimations.ease,
    this.enabled = true,
  });

  /// Builds a frame from the eased progress `t` (0→1) and the
  /// pass-through [child].
  final Widget Function(BuildContext context, double t, Widget child) builder;

  /// Rebuilt-once content threaded to [builder].
  final Widget child;

  final Duration duration;

  /// Wait before the animation begins (useful for staggering lists).
  final Duration delay;

  final Curve curve;

  /// When false the content is shown immediately in its final state.
  final bool enabled;

  @override
  State<EntranceBuilder> createState() => _EntranceBuilderState();
}

class _EntranceBuilderState extends State<EntranceBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!widget.enabled || reduceMotion) {
      _controller.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => widget.builder(
        context,
        widget.curve.transform(_controller.value),
        child!,
      ),
    );
  }
}
