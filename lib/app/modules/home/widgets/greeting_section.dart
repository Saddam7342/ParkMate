import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

/// Home header (`.home-top`): a date eyebrow over the greeting on the
/// left, and a tappable gradient avatar with a live status dot on the
/// right.
class GreetingSection extends StatelessWidget {
  const GreetingSection({
    super.key,
    required this.date,
    required this.greeting,
    required this.name,
    required this.initial,
    this.onAvatarTap,
  });

  final String date;
  final String greeting;
  final String name;
  final String initial;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                date,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text('$greeting, $name', style: AppTextStyles.greeting),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _Avatar(initial: initial, onTap: onAvatarTap),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, this.onTap});

  final String initial;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      pressedScale: 0.9,
      child: SizedBox(
        width: AppSpacing.avatar,
        height: AppSpacing.avatar,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: AppSpacing.avatar,
              height: AppSpacing.avatar,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppGradients.avatar,
                borderRadius: BorderRadius.circular(AppRadius.avatar),
                boxShadow: AppShadows.accentGlowSm,
              ),
              child: Text(
                initial,
                style: AppTextStyles.titleMd.copyWith(
                  fontSize: 18,
                  color: AppColors.onAccent,
                ),
              ),
            ),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success,
                  border: Border.all(color: AppColors.bgPanel, width: 2.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
