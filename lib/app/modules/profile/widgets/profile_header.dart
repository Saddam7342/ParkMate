import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

/// The profile header (`.prof-head`): a large gradient avatar beside the
/// user's name, email and a "spots saved" badge.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.initial,
    required this.name,
    required this.email,
    required this.spotsSaved,
  });

  final String initial;
  final String name;
  final String email;
  final String spotsSaved;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, AppSpacing.xl - 2),
      child: Row(
        children: [
          _Avatar(initial: initial),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: AppTextStyles.h3),
                const SizedBox(height: 3),
                Text(
                  email,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                _SpotsBadge(label: spotsSaved),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.avatarLg,
      height: AppSpacing.avatarLg,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppGradients.avatarLg,
        borderRadius: BorderRadius.circular(AppRadius.avatarLg),
        boxShadow: AppShadows.accentGlowSm,
      ),
      child: Text(
        initial,
        style: AppTextStyles.h2.copyWith(fontSize: 28, color: AppColors.onAccent),
      ),
    );
  }
}

class _SpotsBadge extends StatelessWidget {
  const _SpotsBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.accentStroke),
      ),
      child: Text(
        label,
        style: AppTextStyles.micro.copyWith(
          letterSpacing: 0,
          color: AppColors.textLinkSoft,
        ),
      ),
    );
  }
}
