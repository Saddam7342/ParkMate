import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The hero distance readout (`.dist`): a large counting number with a
/// small unit. Uses the shared [AnimatedCounter] so the value glides
/// as the live distance closes.
class DistanceCounter extends StatelessWidget {
  const DistanceCounter({
    super.key,
    required this.meters,
    this.unit = 'm',
  });

  final num meters;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AnimatedCounter(value: meters, style: AppTextStyles.display),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            unit,
            style: AppTextStyles.h3.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
