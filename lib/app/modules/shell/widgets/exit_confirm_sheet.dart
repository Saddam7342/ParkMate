import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// Confirmation glass bottom sheet shown when the user tries to leave the
/// app from the home tab (system back button or back-swipe).
///
/// Present it with [ExitConfirmSheet.show]; it resolves to `true` when the
/// user confirms they want to exit, and `false` (or `null`) otherwise.
class ExitConfirmSheet extends StatelessWidget {
  const ExitConfirmSheet({super.key});

  /// Shows the sheet and returns whether the user chose to exit.
  static Future<bool> show() async {
    final result = await Get.bottomSheet<bool>(
      const ExitConfirmSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8C0F0C04),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: ClipRRect(
        borderRadius: AppRadius.rXl,
        child: BackdropFilter(
          filter: AppGlass.blurFilter(),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              22,
              14,
              22,
              24 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: AppColors.sheetSurface.withValues(alpha: 0.92),
              borderRadius: AppRadius.rXl,
              border: Border.all(color: AppColors.strokeHi),
              boxShadow: AppShadows.deep,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _grabHandle(),
                const SizedBox(height: 22),
                Center(
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.dangerLight,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Exit ParkMate?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h4.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to close the app?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _GhostButton(
                        label: 'Stay',
                        onTap: () => Get.back<bool>(result: false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Exit',
                        icon: Icons.logout_rounded,
                        onPressed: () => Get.back<bool>(result: true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grabHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4.5,
        decoration: BoxDecoration(
          color: AppColors.glass3,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    );
  }
}

/// Secondary "glass" action, sized to match [PrimaryButton] so the two sit
/// level in the confirmation row.
class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.buttonPadding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.glass,
          borderRadius: AppRadius.rMd,
          border: Border.all(color: AppColors.stroke),
        ),
        child: Text(
          label,
          style: AppTextStyles.button.copyWith(color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
