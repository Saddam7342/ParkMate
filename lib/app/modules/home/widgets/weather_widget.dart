import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The offset weather pill (`.weather`): a glass capsule, right-aligned
/// by design, showing the temperature and a short summary.
class WeatherWidget extends StatelessWidget {
  const WeatherWidget({
    super.key,
    required this.temperature,
    required this.summary,
  });

  final String temperature;
  final String summary;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: GlassContainer(
        blur: AppGlass.blurLight,
        borderRadius: AppRadius.rFull,
        shadows: const [],
        padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.nightlight_round, size: 18, color: AppColors.sunny),
            const SizedBox(width: AppSpacing.xs + 2),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: temperature,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const TextSpan(text: '  '),
                  TextSpan(
                    text: summary,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
