import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// The car illustration in the vehicle status card (`.car-stage`):
/// a side-profile vehicle that gently floats above a pulsing cyan
/// ground glow and a luminous cyan baseline.
///
/// The vehicle is reproduced faithfully from the design's SVG paths
/// (320×140 viewBox) via [_CarPainter], so no asset/SVG dependency is
/// needed. Motion respects reduced-motion through the shared
/// animation primitives.
class AnimatedVehicleIllustration extends StatelessWidget {
  const AnimatedVehicleIllustration({super.key, this.height = 124});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Soft pulsing ground glow beneath the car.
          Positioned(
            bottom: 6,
            child: PulseAnimation(
              maxScale: 1.1,
              minOpacity: 0.65,
              duration: AppAnimations.glowPulse,
              child: Container(
                width: 240,
                height: 26,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x4D00F5FF), Color(0x0000F5FF)],
                  ),
                ),
              ),
            ),
          ),
          // The floating vehicle.
          FloatAnimation(
            amplitude: 4,
            child: SizedBox(
              width: 300,
              height: height,
              child: CustomPaint(painter: _CarPainter()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the side-profile car using the approved design's SVG paths,
/// scaled from its 320×140 viewBox to fit the canvas width.
class _CarPainter extends CustomPainter {
  static const double _vbW = 320;
  static const double _vbH = 140;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _vbW;
    canvas.save();
    // Bottom-align the 320×140 artwork within the canvas.
    canvas.translate(0, size.height - _vbH * scale);
    canvas.scale(scale);

    _paintBody(canvas);
    _paintGlass(canvas);
    _paintLights(canvas);
    _paintWheels(canvas);
    _paintGroundLine(canvas);

    canvas.restore();
  }

  void _paintBody(Canvas canvas) {
    final body = Path()
      ..moveTo(30, 102)
      ..cubicTo(40, 74, 70, 56, 122, 50)
      ..cubicTo(168, 45, 210, 49, 244, 61)
      ..cubicTo(272, 71, 290, 84, 296, 98)
      ..lineTo(297, 104)
      ..cubicTo(297, 111, 290, 116, 281, 116)
      ..lineTo(46, 116)
      ..cubicTo(34, 116, 27, 110, 30, 102)
      ..close();

    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.accentBright,
          AppColors.accent,
          AppColors.accentDarkest,
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(const Rect.fromLTWH(30, 50, 267, 66));
    canvas.drawPath(body, fill);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x40FFFFFF);
    canvas.drawPath(body, stroke);
  }

  void _paintGlass(Canvas canvas) {
    final glass = Path()
      ..moveTo(96, 62)
      ..cubicTo(120, 54, 158, 52, 190, 58)
      ..cubicTo(204, 61, 216, 66, 224, 73)
      ..lineTo(210, 76)
      ..cubicTo(180, 70, 140, 69, 112, 74)
      ..close();

    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xE6CFE6FF), Color(0x595E96FF)],
      ).createShader(const Rect.fromLTWH(96, 52, 128, 24));
    canvas.drawPath(glass, fill);

    // B-pillar highlight.
    final pillar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x66FFFFFF);
    canvas.drawLine(const Offset(163, 56), const Offset(165, 75), pillar);
  }

  void _paintLights(Canvas canvas) {
    final head = Paint()..color = const Color(0xD9CFE6FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 92, 26, 7),
        const Radius.circular(3.5),
      ),
      head,
    );
    final tail = Paint()..color = const Color(0xBFFF8FA8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(258, 92, 30, 7),
        const Radius.circular(3.5),
      ),
      tail,
    );
  }

  void _paintWheels(Canvas canvas) {
    void wheel(double cx) {
      final tyre = Paint()..color = AppColors.bg0;
      canvas.drawCircle(Offset(cx, 116), 19, tyre);
      final rim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0x4DFFFFFF);
      canvas.drawCircle(Offset(cx, 116), 19, rim);
      final hub = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.accentLight;
      canvas.drawCircle(Offset(cx, 116), 9, hub);
    }

    wheel(95);
    wheel(232);
  }

  void _paintGroundLine(Canvas canvas) {
    const rect = Rect.fromLTWH(40, 135, 240, 2.5);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x0000F5FF), AppColors.cyan, Color(0x0000F5FF)],
        stops: [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(1.25)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CarPainter oldDelegate) => false;
}
