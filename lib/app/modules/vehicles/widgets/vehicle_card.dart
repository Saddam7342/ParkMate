import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import 'vehicle_stats_card.dart';
import 'vehicle_type_ui.dart';

/// A garage vehicle (`.vehicle-card`): an art tile, the name (with a
/// "Default" badge), the plate, an options button, and the divided
/// [VehicleStatsCard] beneath.
class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.sessions,
    this.avgStay = '—',
    this.distance = '—',
    this.onOptions,
  });

  final Vehicle vehicle;

  /// Real session count for this vehicle, from parking history.
  final int sessions;
  final String avgStay;
  final String distance;
  final VoidCallback? onOptions;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _ArtTile(type: vehicle.type),
              const SizedBox(width: AppSpacing.md - 1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vehicle.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleLg.copyWith(fontSize: 16.5),
                          ),
                        ),
                        if (vehicle.isDefault) ...[
                          const SizedBox(width: AppSpacing.xs),
                          const _DefaultBadge(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vehicle.plate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              FloatingGlassButton.icon(
                size: 38,
                borderRadius: BorderRadius.circular(AppRadius.xs - 1),
                onTap: onOptions ?? () {},
                child: const Icon(Icons.more_horiz,
                    size: 18, color: AppColors.textSecondary),
              ),
            ],
          ),
          VehicleStatsCard(
            stats: [
              (value: '$sessions', caption: 'sessions'),
              (value: avgStay, caption: 'avg stay'),
              (value: distance, caption: 'walked back'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArtTile extends StatelessWidget {
  const _ArtTile({required this.type});

  final VehicleType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppGradients.accentTile,
        borderRadius: BorderRadius.circular(AppRadius.md - 4),
        border: Border.all(color: const Color(0x388A9A5B)),
      ),
      child: Icon(type.icon, size: 30, color: type.color),
    );
  }
}

class _DefaultBadge extends StatelessWidget {
  const _DefaultBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Text(
        'DEFAULT',
        style: AppTextStyles.micro.copyWith(
          fontSize: 9.5,
          letterSpacing: 0.8,
          color: AppColors.successLight,
        ),
      ),
    );
  }
}
