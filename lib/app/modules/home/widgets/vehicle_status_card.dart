import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import 'animated_vehicle_illustration.dart';

/// The vehicle status block on Home (`.vcard`): a "Parked · Safe"
/// status pill, the vehicle name, its location, a "saved N ago" line,
/// a quick "find" action, and the floating car illustration.
///
/// Composes the shared [StatusCard] and feeds the
/// [AnimatedVehicleIllustration] in as its footer.
class VehicleStatusCard extends StatelessWidget {
  const VehicleStatusCard({
    super.key,
    required this.status,
    required this.vehicleName,
    required this.location,
    required this.savedAgo,
    this.onTap,
    this.onFindTap,
  });

  final String status;
  final String vehicleName;
  final String location;
  final String savedAgo;
  final VoidCallback? onTap;
  final VoidCallback? onFindTap;

  @override
  Widget build(BuildContext context) {
    return StatusCard(
      statusLabel: status,
      title: vehicleName,
      onTap: onTap,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.textLink),
              const SizedBox(width: AppSpacing.xxs + 2),
              Flexible(
                child: Text(
                  location,
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text.rich(
            TextSpan(
              style: AppTextStyles.captionSm,
              children: [
                const TextSpan(text: 'Saved '),
                TextSpan(
                  text: savedAgo,
                  style: AppTextStyles.captionSm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const TextSpan(text: ' ago'),
              ],
            ),
          ),
        ],
      ),
      trailing: FloatingGlassButton.icon(
        size: 40,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        onTap: onFindTap ?? () {},
        child: const Icon(Icons.near_me, size: 18, color: AppColors.cyan),
      ),
      footer: const Padding(
        padding: EdgeInsets.only(top: AppSpacing.xs),
        child: AnimatedVehicleIllustration(),
      ),
    );
  }
}
