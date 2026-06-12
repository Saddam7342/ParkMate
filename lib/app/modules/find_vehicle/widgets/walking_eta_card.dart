import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The walking-time pill (`.eta-pills .chip`): a glass capsule with a
/// walk glyph and the live ETA.
class WalkingEtaCard extends StatelessWidget {
  const WalkingEtaCard({super.key, required this.etaMinutes});

  final int etaMinutes;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      blur: AppGlass.blurLight,
      borderRadius: AppRadius.rFull,
      shadows: const [],
      padding: AppSpacing.chipPadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.directions_walk_rounded,
              size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text.rich(
            TextSpan(
              style: AppTextStyles.caption,
              children: [
                TextSpan(
                  text: '$etaMinutes min',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const TextSpan(text: ' walk'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
