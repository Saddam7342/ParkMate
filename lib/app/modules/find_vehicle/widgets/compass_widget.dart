import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// The signature compass (`#compassSvg`): a glass dial with ticks and
/// cardinal letters that rotates against the device [headingDeg], a
/// needle and target blip that swing to the vehicle's
/// [relativeBearingDeg], and a static centre hub — all over a soft
/// pulsing glow.
///
/// Both rotating layers are driven by [CompassRotationAnimation], so
/// they ease the **shortest way** as the live bearing crosses 0°/360°.
/// Reproduced from the design's SVG (300×300 viewBox) via painters, so
/// no asset dependency is needed.
class CompassWidget extends StatelessWidget {
  const CompassWidget({
    super.key,
    required this.headingDeg,
    required this.relativeBearingDeg,
    this.size = 286,
  });

  /// Device heading — the dial counter-rotates by this.
  final double headingDeg;

  /// Bearing to the vehicle — the needle/blip point here.
  final double relativeBearingDeg;

  final double size;

  static const double _deg2rad = math.pi / 180;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Soft pulsing glow behind the dial.
          IgnorePointer(
            child: PulseAnimation(
              maxScale: 1.06,
              minOpacity: 0.7,
              duration: AppAnimations.glowPulse,
              child: Container(
                width: size * 1.05,
                height: size * 1.05,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: 0.16),
                      AppColors.accent.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.65],
                  ),
                ),
              ),
            ),
          ),
          // Dial face (ticks + cardinal letters) — counter-rotates.
          CompassRotationAnimation(
            angle: -headingDeg * _deg2rad,
            child: _paint(const _DialPainter()),
          ),
          // Needle + target blip — swing to the vehicle bearing.
          CompassRotationAnimation(
            angle: relativeBearingDeg * _deg2rad,
            child: _paint(const _NeedlePainter()),
          ),
          // Static centre hub.
          _paint(const _HubPainter()),
        ],
      ),
    );
  }

  Widget _paint(CustomPainter painter) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: painter),
    );
  }
}

// ─────────────────────────── Painters ────────────────────────────
// All paint in the design's 300×300 coordinate space, scaled to fit.

const Offset _c = Offset(150, 150);

void _scaleToViewBox(Canvas canvas, Size size) {
  canvas.scale(size.width / 300);
}

class _DialPainter extends CustomPainter {
  const _DialPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _scaleToViewBox(canvas, size);

    // Outer + inner discs.
    canvas
      ..drawCircle(_c, 143, Paint()..color = const Color(0x0DFFFFFF))
      ..drawCircle(
          _c,
          143,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0x24FFFFFF))
      ..drawCircle(_c, 124, Paint()..color = const Color(0x731A1B12))
      ..drawCircle(
          _c,
          124,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0x14FFFFFF));

    _paintDashedRing(canvas);
    _paintTicks(canvas);
    _paintCardinals(canvas);

    canvas.restore();
  }

  void _paintDashedRing(Canvas canvas) {
    final dot = Paint()..color = AppColors.accent.withValues(alpha: 0.22);
    const r = 96.0;
    for (var deg = 0; deg < 360; deg += 7) {
      final a = deg * math.pi / 180;
      canvas.drawCircle(
        _c + Offset(math.sin(a) * r, -math.cos(a) * r),
        0.9,
        dot,
      );
    }
  }

  void _paintTicks(Canvas canvas) {
    for (var i = 0; i < 60; i++) {
      final a = i * 6 * math.pi / 180;
      final major = i % 15 == 0;
      final len = major ? 12.0 : 6.0;
      final sin = math.sin(a);
      final cos = math.cos(a);
      final p1 = _c + Offset(sin * 124, -cos * 124);
      final p2 = _c + Offset(sin * (124 - len), -cos * (124 - len));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = major ? 2 : 1.2
          ..color = Color(major ? 0x80F4F7FF : 0x2EF4F7FF),
      );
    }
  }

  void _paintCardinals(Canvas canvas) {
    _label(canvas, 'N', const Offset(150, 35), AppColors.cyan, 15);
    _label(canvas, 'E', const Offset(268, 150), const Color(0x73F4F7FF), 13);
    _label(canvas, 'S', const Offset(150, 268), const Color(0x73F4F7FF), 13);
    _label(canvas, 'W', const Offset(32, 150), const Color(0x73F4F7FF), 13);
  }

  void _label(Canvas canvas, String text, Offset at, Color color, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DialPainter old) => false;
}

class _NeedlePainter extends CustomPainter {
  const _NeedlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _scaleToViewBox(canvas, size);

    // North (active) needle.
    final up = Path()
      ..moveTo(150, 62)
      ..lineTo(168, 152)
      ..lineTo(150, 140)
      ..lineTo(132, 152)
      ..close();
    canvas.drawPath(
      up,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.cyan, AppColors.accent],
        ).createShader(const Rect.fromLTWH(132, 62, 36, 90)),
    );
    canvas.drawPath(
      up,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x66FFFFFF),
    );

    // South (passive) needle.
    final down = Path()
      ..moveTo(150, 238)
      ..lineTo(160, 158)
      ..lineTo(150, 166)
      ..lineTo(140, 158)
      ..close();
    canvas.drawPath(down, Paint()..color = const Color(0x2EF4F7FF));

    // Target blip at the top of the (rotating) needle layer.
    canvas.drawCircle(const Offset(150, 48), 5, Paint()..color = AppColors.success);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_NeedlePainter old) => false;
}

class _HubPainter extends CustomPainter {
  const _HubPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _scaleToViewBox(canvas, size);
    canvas
      ..drawCircle(_c, 13, Paint()..color = AppColors.dialogSurface)
      ..drawCircle(
          _c,
          13,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(0x66FFFFFF))
      ..drawCircle(_c, 4.5, Paint()..color = AppColors.cyan);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HubPainter old) => false;
}
