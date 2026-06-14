import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// Confirmation dialog for completing a parking session.
///
/// Returns `true` via [Get.back] when the user confirms they found the
/// vehicle, otherwise `false`/null. Built from the existing design
/// system (glass card + primary button) — no new visual language.
class FoundVehicleDialog extends StatelessWidget {
  const FoundVehicleDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        // A dialog route has no Scaffold/Material ancestor, so bare Text
        // would render with the default debug style (yellow, underlined).
        // A transparent Material restores the design's text styling.
        child: Material(
          type: MaterialType.transparency,
          child: GlassContainer(
            borderRadius: AppRadius.rXl,
            fillColor: AppColors.dialogSurface,
            strokeColor: AppColors.strokeHi,
            sheen: true,
            innerHighlight: true,
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withValues(alpha: 0.14),
                  border:
                      Border.all(color: AppColors.success.withValues(alpha: 0.35)),
                ),
                child: const Icon(Icons.check_circle_outline_rounded,
                    size: 28, color: AppColors.successLight),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Found your vehicle?',
                textAlign: TextAlign.center,
                style: AppTextStyles.h3.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 7),
              Text(
                'This completes the parking session and clears your active '
                'spot. It stays in your history.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: "Yes, I found it",
                icon: Icons.check_rounded,
                onPressed: () => Get.back<bool>(result: true),
              ),
              const SizedBox(height: AppSpacing.ctaGap),
              ScaleTapAnimation(
                onTap: () => Get.back<bool>(result: false),
                child: GlassContainer(
                  width: double.infinity,
                  blur: AppGlass.blurLight,
                  borderRadius: AppRadius.rMd,
                  shadows: const [],
                  padding: AppSpacing.buttonPadding,
                  alignment: Alignment.center,
                  child: Text(
                    'Not yet',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
