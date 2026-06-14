import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// Home "active parking" panel — shown in place of the park orb while a
/// spot is saved. Surfaces the latest spot (place + address), the
/// distance to it and how long ago it was saved, plus a "Take Me Back"
/// CTA that jumps into wayfinding.
class ActiveParkingPanel extends StatelessWidget {
  const ActiveParkingPanel({
    super.key,
    required this.place,
    required this.address,
    required this.distanceLabel,
    required this.savedAgo,
    required this.onTakeMeBack,
  });

  final String place;
  final String address;
  final String distanceLabel;
  final String savedAgo;
  final VoidCallback onTakeMeBack;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppGradients.accentTile,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(color: AppColors.accentStroke),
                ),
                child: const Icon(Icons.local_parking_rounded,
                    size: 20, color: AppColors.textLink),
              ),
              const SizedBox(width: AppSpacing.sm + 1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd.copyWith(letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.captionSm,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const _ParkedPill(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _meta(Icons.directions_walk_rounded, distanceLabel)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _meta(Icons.schedule_rounded, 'Saved $savedAgo')),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Take Me Back',
            icon: Icons.near_me,
            onPressed: onTakeMeBack,
          ),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.glass,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.textTertiary),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionSm.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small "Parked" status pill with a live dot.
class _ParkedPill extends StatelessWidget {
  const _ParkedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.successFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.successStroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.successLight,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Parked',
            style: AppTextStyles.micro.copyWith(
              color: AppColors.successLight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
