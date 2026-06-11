import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';
import 'liquid_glass_card.dart';

/// A countdown widget pairing a circular progress ring (with a centre
/// percentage label) and a time-remaining readout — the Home parking
/// timer.
///
/// [progress] (0–1) drives the ring and the percent label and animates
/// smoothly between updates. When [warn] is true the accent flips to
/// the warning colour (the design highlights an expiring meter).
/// Caption and time text are caller-supplied, so it works for any
/// countdown, not just parking.
class ParkingTimerCard extends StatelessWidget {
  const ParkingTimerCard({
    super.key,
    required this.progress,
    required this.timeLabel,
    this.caption = 'Expires in',
    this.warn = false,
    this.accentColor = AppColors.cyan,
    this.warnColor = AppColors.warning,
    this.onTap,
  });

  /// Fraction of time remaining, 0–1.
  final double progress;

  /// Large remaining-time text (e.g. "1h 12m").
  final String timeLabel;

  /// Small label above the time.
  final String caption;

  /// Switches the accent to [warnColor].
  final bool warn;

  final Color accentColor;
  final Color warnColor;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = warn ? warnColor : accentColor;
    final clamped = progress.clamp(0.0, 1.0);

    return LiquidGlassCard(
      onTap: onTap,
      borderRadius: AppRadius.rMd,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.md + 1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: AppAnimations.fast,
            curve: AppAnimations.ease,
            builder: (_, value, __) => _ProgressRing(
              value: value,
              color: color,
              size: 62,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(caption.toUpperCase(), style: AppTextStyles.eyebrow),
                const SizedBox(height: AppSpacing.xxs + 1),
                Text(
                  timeLabel,
                  style: AppTextStyles.numeric(AppTextStyles.h4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A circular progress ring with a centred percentage label.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.value,
    required this.color,
    required this.size,
  });

  final double value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(value: value, color: color),
        child: Center(
          child: Text(
            '${(value * 100).round()}%',
            style: AppTextStyles.micro.copyWith(
              color: color,
              letterSpacing: 0,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.color});

  final double value;
  final Color color;

  static const _stroke = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.width - _stroke) / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = AppColors.glass2;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}
