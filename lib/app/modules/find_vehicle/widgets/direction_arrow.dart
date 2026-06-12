import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// The heading hint (`.dir`): an arrow that rotates to the vehicle's
/// [relativeBearingDeg] beside a "Head <direction>" label.
///
/// The arrow uses [CompassRotationAnimation] so it tracks the live
/// bearing smoothly and along the shortest path.
class DirectionArrow extends StatelessWidget {
  const DirectionArrow({
    super.key,
    required this.relativeBearingDeg,
    required this.label,
  });

  final double relativeBearingDeg;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CompassRotationAnimation(
          angle: relativeBearingDeg * math.pi / 180,
          child: const Icon(
            Icons.arrow_upward_rounded,
            size: 15,
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(width: 7),
        Text.rich(
          TextSpan(
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            children: [
              const TextSpan(text: 'Head '),
              TextSpan(
                text: label,
                style: AppTextStyles.bodySm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
