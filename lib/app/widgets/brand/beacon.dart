import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import 'beacon_painter.dart';

/// The living [BeaconPainter] as a self-contained widget: a slow orbit
/// plus a gentle node "breathe". Drop it into onboarding, empty/success
/// states, or anywhere the brand mark should feel alive.
///
/// `brand`/`searching` moods orbit; `found`/`resting` hold still (just
/// breathe). All motion pauses under reduced-motion.
class Beacon extends StatefulWidget {
  const Beacon({
    super.key,
    this.size = 96,
    this.mood = BeaconMood.brand,
    this.animate = true,
  });

  final double size;
  final BeaconMood mood;
  final bool animate;

  @override
  State<Beacon> createState() => _BeaconState();
}

class _BeaconState extends State<Beacon> with TickerProviderStateMixin {
  late final AnimationController _spin;
  late final AnimationController _breathe;

  bool get _spins =>
      widget.mood == BeaconMood.brand || widget.mood == BeaconMood.searching;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: widget.mood == BeaconMood.searching
          ? const Duration(milliseconds: 3200)
          : const Duration(seconds: 14),
    );
    _breathe =
        AnimationController(vsync: this, duration: AppAnimations.glowPulse);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final live = widget.animate && !reduce;
    if (live && _spins) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      _spin.stop();
    }
    if (live) {
      if (!_breathe.isAnimating) _breathe.repeat(reverse: true);
    } else {
      _breathe.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_spin, _breathe]),
          builder: (_, __) => CustomPaint(
            painter: BeaconPainter(
              spin: _spin.value * 2 * math.pi,
              nodeScale: 0.96 + 0.08 * _breathe.value,
              mood: widget.mood,
            ),
          ),
        ),
      ),
    );
  }
}
