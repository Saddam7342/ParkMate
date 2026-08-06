import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';

/// The car illustration in the vehicle status card (`.car-stage`): a
/// sleek, side-profile crossover that gently floats above a soft amber
/// ground glow.
///
/// Painted with [CarPainter] (no asset/SVG dependency). Motion respects
/// reduced-motion through the shared animation primitives.
class AnimatedVehicleIllustration extends StatelessWidget {
  const AnimatedVehicleIllustration({super.key, this.height = 128});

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
            bottom: 4,
            child: PulseAnimation(
              maxScale: 1.1,
              minOpacity: 0.6,
              duration: AppAnimations.glowPulse,
              child: Container(
                width: 250,
                height: 24,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x40E0A94F), Color(0x00E0A94F)],
                  ),
                ),
              ),
            ),
          ),
          // The floating vehicle.
          FloatAnimation(
            amplitude: 4,
            child: SizedBox(
              width: 306,
              height: height,
              child: CustomPaint(painter: CarPainter()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a modern crossover in side profile, scaled from a 320×150
/// design space to fit the canvas width.
class CarPainter extends CustomPainter {
  static const double _vbW = 320;
  static const double _vbH = 150;

  // Wheel geometry (design space).
  static const double _frontCx = 86;
  static const double _rearCx = 236;
  static const double _wheelCy = 116;
  static const double _wheelR = 21;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _vbW;
    canvas.save();
    canvas.translate(0, size.height - _vbH * scale);
    canvas.scale(scale);

    _groundShadow(canvas);
    _body(canvas);
    _rocker(canvas);
    _glass(canvas);
    _accentLine(canvas);
    _lights(canvas);
    _wheel(canvas, _frontCx);
    _wheel(canvas, _rearCx);

    canvas.restore();
  }

  // ── The body silhouette ──
  Path _bodyPath() => Path()
    ..moveTo(20, 110)
    ..cubicTo(20, 92, 26, 84, 44, 79)
    ..cubicTo(58, 75, 70, 74, 86, 72)
    ..cubicTo(96, 64, 106, 55, 122, 49)
    ..cubicTo(140, 43, 168, 41, 196, 42)
    ..cubicTo(220, 43, 236, 47, 250, 56)
    ..cubicTo(264, 64, 276, 72, 292, 78)
    ..cubicTo(304, 82, 306, 92, 305, 106)
    ..lineTo(305, 110)
    ..cubicTo(305, 115, 300, 118, 292, 118)
    ..lineTo(33, 118)
    ..cubicTo(25, 118, 20, 115, 20, 110)
    ..close();

  void _body(Canvas canvas) {
    final body = _bodyPath();
    // Glossy olive paintwork: bright top → mid → deep bottom.
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFBBC98A), Color(0xFF8A9A5B), Color(0xFF56683A)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(const Rect.fromLTWH(20, 41, 286, 77)),
    );
    // Top sheen — a soft highlight running along the roof/hood.
    canvas.drawPath(
      body,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x33FFFFFF), Color(0x00FFFFFF)],
          stops: [0.0, 0.35],
        ).createShader(const Rect.fromLTWH(20, 41, 286, 50)),
    );
    // Crisp outline.
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0x593A4522),
    );
  }

  // ── Darker sill / rocker panel to ground the car ──
  void _rocker(Canvas canvas) {
    canvas.save();
    canvas.clipPath(_bodyPath());
    canvas.drawRRect(
      RRect.fromLTRBR(24, 105, 302, 120, const Radius.circular(6)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x004A5530), Color(0xCC33401F)],
        ).createShader(const Rect.fromLTWH(24, 100, 278, 20)),
    );
    canvas.restore();
  }

  // ── Greenhouse (tinted glass) ──
  void _glass(Canvas canvas) {
    final glass = Path()
      ..moveTo(99, 69)
      ..cubicTo(108, 59, 118, 53, 131, 51)
      ..lineTo(195, 50)
      ..cubicTo(214, 51, 227, 54, 238, 61)
      ..lineTo(233, 67)
      ..cubicTo(210, 61, 140, 61, 110, 67)
      ..close();
    canvas.drawPath(
      glass,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF272C1C), Color(0xFF10120A)],
        ).createShader(const Rect.fromLTWH(99, 50, 139, 20)),
    );
    // Reflection streak across the glass.
    final streak = Path()
      ..moveTo(120, 56)
      ..lineTo(140, 55)
      ..lineTo(126, 66)
      ..lineTo(112, 66)
      ..close();
    canvas.drawPath(streak, Paint()..color = const Color(0x24FFFFFF));
    // B-pillar.
    canvas.drawLine(
      const Offset(171, 51),
      const Offset(170, 65),
      Paint()
        ..strokeWidth = 2
        ..color = const Color(0x4610120A),
    );
  }

  // ── Character line down the flank ──
  void _accentLine(Canvas canvas) {
    final line = Path()
      ..moveTo(40, 93)
      ..cubicTo(120, 88, 210, 88, 294, 92);
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0x4DE0A94F),
    );
  }

  // ── Head- and tail-lights ──
  void _lights(Canvas canvas) {
    // Headlight (front, warm cream).
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        22, 85, 40, 92,
        topLeft: const Radius.circular(4),
        bottomLeft: const Radius.circular(4),
      ),
      Paint()..color = const Color(0xF2F4F1E6),
    );
    // Taillight (rear, amber LED bar).
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        290, 84, 304, 94,
        topRight: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ),
      Paint()..color = const Color(0xF2E0A94F),
    );
  }

  // ── Alloy wheel: arch + tyre + spoked rim + hub ──
  void _wheel(Canvas canvas, double cx) {
    final center = Offset(cx, _wheelCy);
    // Wheel arch (dark well behind the tyre).
    canvas.drawCircle(
        center, _wheelR + 3, Paint()..color = const Color(0xFF141509));
    // Tyre.
    canvas.drawCircle(
        center, _wheelR, Paint()..color = const Color(0xFF1B1C12));
    canvas.drawCircle(
      center,
      _wheelR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0x22FFFFFF),
    );
    // Rim.
    final rimRect = Rect.fromCircle(center: center, radius: 10);
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFB4C285), Color(0xFF6E7D45)],
        ).createShader(rimRect),
    );
    // Spokes.
    final spoke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x66F4F1E6);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawLine(
        center + Offset(math.cos(a) * 3.5, math.sin(a) * 3.5),
        center + Offset(math.cos(a) * 8.5, math.sin(a) * 8.5),
        spoke,
      );
    }
    // Hub.
    canvas.drawCircle(center, 3.2, Paint()..color = const Color(0xFFF4F1E6));
    // Rim edge.
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x40F4F1E6),
    );
  }

  void _groundShadow(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(46, 132, 234, 14),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x59000000), Color(0x00000000)],
        ).createShader(const Rect.fromLTWH(46, 132, 234, 14))
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(CarPainter oldDelegate) => false;
}
