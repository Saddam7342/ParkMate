import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// The dashed "Add a vehicle" button (`.addv`): a full-width dashed
/// outline with a plus glyph, springing on press.
class AddVehicleButton extends StatelessWidget {
  const AddVehicleButton({
    super.key,
    required this.onTap,
    this.label = 'Add a vehicle',
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      pressedScale: 0.98,
      child: DottedBorderBox(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.buttonV),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, size: 17, color: AppColors.textLink),
              const SizedBox(width: 9),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textLink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded-rectangle container with a dashed border and a faint
/// accent wash — the "add" affordance fill.
class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: AppColors.textLink.withValues(alpha: 0.35),
          radius: AppRadius.md,
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dash = 6.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, d + dash),
          paint,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
