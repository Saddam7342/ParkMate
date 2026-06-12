import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The signature "I've Parked" zone (`.orb-zone`): the glowing orb
/// (with its radar rings, idle float and save-burst) above a hint
/// line. Wraps the shared [GlowingOrbButton].
class ParkVehicleOrbButton extends StatelessWidget {
  const ParkVehicleOrbButton({
    super.key,
    required this.label,
    required this.hint,
    this.onPressed,
  });

  final String label;
  final String hint;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The orb reserves extra space for its radar/ripple; scale it
        // down if the screen is narrower than that reservation so it
        // never overflows on small devices.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: GlowingOrbButton(
            label: label,
            onTap: onPressed ?? () {},
            icon: const Icon(
              Icons.local_parking_rounded,
              size: 32,
              color: AppColors.onAccent,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: AppTextStyles.captionSm.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}
