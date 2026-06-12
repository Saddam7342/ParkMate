import 'package:flutter/material.dart';

import '../../core/animation/animations.dart';
import '../../core/theme/app_theme.dart';

/// The app's primary call-to-action (`.btn.primary`): a gradient-filled
/// button with an accent glow and a spring press. Full-width by default.
///
/// ```dart
/// PrimaryButton(label: 'Take Me Back', icon: Icons.near_me, onPressed: …);
/// PrimaryButton(label: 'Save', expand: false, onPressed: …);
/// ```
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Stretch to the full available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onPressed,
      child: Container(
        width: expand ? double.infinity : null,
        padding: AppSpacing.buttonPadding,
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryButton,
          borderRadius: AppRadius.rMd,
          boxShadow: AppShadows.accentGlow,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: AppColors.onAccent),
              const SizedBox(width: 10),
            ],
            Text(label, style: AppTextStyles.button),
          ],
        ),
      ),
    );
  }
}
