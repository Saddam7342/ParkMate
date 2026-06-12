import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

/// The slot metadata row (`.spot-meta`): a set of small labelled value
/// tiles ("Saved at", "Floor", "Slot"). Floor and slot are emphasised
/// in cyan, as in the design.
///
/// Rendered inside [ParkingLocationCard] but kept independent so it can
/// be reused wherever parking metadata is summarised.
class ParkingSlotCard extends StatelessWidget {
  const ParkingSlotCard({
    super.key,
    required this.savedAt,
    required this.floor,
    required this.slot,
  });

  final String savedAt;
  final String floor;
  final String slot;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [
        _MetaChip(label: 'Saved at', value: savedAt),
        _MetaChip(label: 'Floor', value: floor, highlight: true),
        _MetaChip(label: 'Slot', value: slot, highlight: true),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.glass,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label.toUpperCase(), style: AppTextStyles.micro),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.titleMd.copyWith(
              color: highlight ? AppColors.cyan : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
