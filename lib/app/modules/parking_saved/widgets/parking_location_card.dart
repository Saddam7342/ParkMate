import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import 'parking_slot_card.dart';

/// The saved-spot card (`.spot-card`): a pinned address over the slot
/// metadata. Composes the shared [LiquidGlassCard] and embeds
/// [ParkingSlotCard].
class ParkingLocationCard extends StatelessWidget {
  const ParkingLocationCard({
    super.key,
    required this.placeName,
    required this.address,
    required this.savedAt,
    required this.floor,
    required this.slot,
  });

  final String placeName;
  final String address;
  final String savedAt;
  final String floor;
  final String slot;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Pin(),
              const SizedBox(width: AppSpacing.sm + 1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      placeName,
                      style: AppTextStyles.titleLg.copyWith(fontSize: 16.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      address,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md - 1),
          ParkingSlotCard(savedAt: savedAt, floor: floor, slot: slot),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 2),
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppGradients.accentTile,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: const Color(0x408A9A5B)),
      ),
      child: const Icon(Icons.location_on, size: 18, color: AppColors.cyan),
    );
  }
}
