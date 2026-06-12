import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// The hero success mark (`.checkwrap`): a soft pulsing halo behind a
/// success ring that draws itself, followed by a checkmark that strokes
/// in — reproducing the design's `dash` animations.
///
/// Plays once on mount. Under reduced-motion it renders the completed
/// mark immediately.
class SuccessAnimation extends StatefulWidget {
  const SuccessAnimation({
    super.key,
    this.size = 118,
    this.color = AppColors.success,
  });

  final double size;
  final Color color;

  @override
  State<SuccessAnimation> createState() => _SuccessAnimationState();
}

class _SuccessAnimationState extends State<SuccessAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  // Ring draws over the first ~60%, the checkmark over the last ~40%,
  // mirroring the staggered `dash` keyframes in the design.
  late final Animation<double> _ring = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.1, 0.6, curve: AppAnimations.ease),
  );
  late final Animation<double> _check = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.6, 1.0, curve: AppAnimations.ease),
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.checkRing + AppAnimations.checkMark,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Pulsing halo.
          PulseAnimation(
            maxScale: 1.08,
            minOpacity: 0.6,
            duration: AppAnimations.glowPulse,
            child: Container(
              width: widget.size * 1.4,
              height: widget.size * 1.4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    widget.color.withValues(alpha: 0.28),
                    widget.color.withValues(alpha: 0),
                  ],
                  stops: const [0.0, 0.65],
                ),
              ),
            ),
          ),
          // Ring + checkmark.
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) => CustomPaint(
              size: Size.square(widget.size),
              painter: _CheckPainter(
                ringProgress: _ring.value,
                checkProgress: _check.value,
                color: widget.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.ringProgress,
    required this.checkProgress,
    required this.color,
  });

  final double ringProgress;
  final double checkProgress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 118;
    canvas.save();
    canvas.scale(scale);

    const center = Offset(59, 59);
    const radius = 49.0;

    // Faint filled disc.
    canvas.drawCircle(center, radius, Paint()..color = color.withValues(alpha: 0.07));

    // Ring drawing from the top, clockwise.
    if (ringProgress > 0) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * ringProgress.clamp(0.0, 1.0),
        false,
        ringPaint,
      );
    }

    // Checkmark stroking in.
    if (checkProgress > 0) {
      final mark = Path()
        ..moveTo(39, 60.5)
        ..lineTo(53, 74)
        ..lineTo(80, 46);
      final metric = mark.computeMetrics().first;
      final drawn = metric.extractPath(0, metric.length * checkProgress.clamp(0.0, 1.0));
      final checkPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color;
      canvas.drawPath(drawn, checkPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.ringProgress != ringProgress ||
      old.checkProgress != checkProgress ||
      old.color != color;
}
