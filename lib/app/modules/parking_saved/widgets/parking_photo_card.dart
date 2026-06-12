import 'dart:io';

import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// The saved parking photo (`.photo-card`). Shows the captured image
/// when [imagePath] is set; otherwise a stylised garage placeholder
/// that, when [onTap] is provided, invites capturing a photo.
class ParkingPhotoCard extends StatelessWidget {
  const ParkingPhotoCard({
    super.key,
    required this.levelLabel,
    this.slotLabel = '—',
    this.imagePath,
    this.onTap,
  });

  final String levelLabel;
  final String slotLabel;

  /// Path to a captured image, or null to show the "add photo" placeholder.
  final String? imagePath;
  final VoidCallback? onTap;

  bool get _hasImage => imagePath != null && imagePath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: AppRadius.rMd,
      child: Container(
        constraints: const BoxConstraints(minHeight: 128),
        decoration: BoxDecoration(
          borderRadius: AppRadius.rMd,
          border: Border.all(color: AppColors.stroke),
          boxShadow: AppShadows.soft,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_hasImage)
              Image.file(File(imagePath!), fit: BoxFit.cover)
            else
              CustomPaint(painter: _GaragePainter(slotLabel: slotLabel)),
            // LEVEL badge (top-left).
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cyanFill,
                  borderRadius: BorderRadius.circular(AppRadius.xs - 6),
                  border: Border.all(color: AppColors.cyanStroke),
                ),
                child: Text(
                  levelLabel,
                  style: AppTextStyles.micro.copyWith(
                    color: AppColors.cyan,
                    letterSpacing: 0.5,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
            // PHOTO tag (bottom-left).
            Positioned(
              left: 11,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0x99080C1C),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.stroke),
                ),
                child: Text(
                  _hasImage ? 'PHOTO' : 'ADD PHOTO',
                  style: AppTextStyles.micro.copyWith(letterSpacing: 0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return card;
    return ScaleTapAnimation(onTap: onTap, pressedScale: 0.97, child: card);
  }
}

/// Paints the garage scene from the design's 180×130 SVG.
class _GaragePainter extends CustomPainter {
  _GaragePainter({required this.slotLabel});

  final String slotLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 180;
    final sy = size.height / 130;
    canvas.save();
    canvas.scale(sx, sy);

    // Background radial.
    final bg = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.5),
        radius: 1.0,
        colors: [Color(0xFF27355E), Color(0xFF101729)],
      ).createShader(const Rect.fromLTWH(0, 0, 180, 130));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 180, 130), bg);

    // Floor band.
    canvas.drawRect(
      const Rect.fromLTWH(0, 96, 180, 34),
      Paint()..color = const Color(0xFF0C1322),
    );

    // Pillars.
    final pillar = Paint()..color = const Color(0xFF1B2745);
    canvas.drawPath(
      Path()
        ..moveTo(20, 96)
        ..lineTo(20, 60)
        ..lineTo(34, 60)
        ..lineTo(34, 96)
        ..close(),
      pillar,
    );
    canvas.drawPath(
      Path()
        ..moveTo(150, 96)
        ..lineTo(150, 58)
        ..lineTo(166, 58)
        ..lineTo(166, 96)
        ..close(),
      pillar,
    );

    // Bay stripes.
    final stripe = Paint()..color = const Color(0x80F4F7FF);
    for (final x in [48.0, 126.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 100, 3, 22),
          const Radius.circular(1.5),
        ),
        stripe,
      );
    }

    // Car silhouette.
    final car = Path()
      ..moveTo(62, 96)
      ..cubicTo(66, 84, 76, 78, 92, 77)
      ..cubicTo(106, 76, 118, 79, 126, 86)
      ..cubicTo(131, 90, 133, 93, 133, 96)
      ..close();
    canvas.drawPath(car, Paint()..color = const Color(0xE64F8CFF));
    for (final cx in [78.0, 117.0]) {
      canvas.drawCircle(Offset(cx, 96), 6.5, Paint()..color = AppColors.bg0);
      canvas.drawCircle(
        Offset(cx, 96),
        6.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.textLink,
      );
    }

    // Ceiling light.
    canvas.drawCircle(
        const Offset(160, 20), 7, Paint()..color = const Color(0x40FFD66B));
    canvas.drawCircle(
        const Offset(160, 20), 3.2, Paint()..color = const Color(0xCCFFD66B));

    // Slot text on the floor.
    final tp = TextPainter(
      text: TextSpan(
        text: slotLabel,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Color(0xE68DB4FF),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(88 - tp.width / 2, 108));

    canvas.restore();
  }

  @override
  bool shouldRepaint(_GaragePainter old) => old.slotLabel != slotLabel;
}
