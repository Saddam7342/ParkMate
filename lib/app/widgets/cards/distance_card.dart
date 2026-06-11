import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../effects/animated_counter.dart';
import 'liquid_glass_card.dart';

/// A compact widget showing a distance (or any measured value) as a
/// large animated numeral with a unit and a supporting caption — the
/// Home "Distance" widget.
///
/// The value animates via [AnimatedCounter] so live updates glide.
/// Everything (label, unit, caption, icon, colour) is configurable,
/// so it doubles as a generic "big metric" tile.
class DistanceCard extends StatelessWidget {
  const DistanceCard({
    super.key,
    required this.value,
    this.label = 'Distance',
    this.unit = 'm away',
    this.caption,
    this.icon,
    this.accentColor = AppColors.cyan,
    this.valueFormatter,
    this.onTap,
  });

  /// The measured value (animates when it changes).
  final num value;

  /// Uppercase eyebrow label.
  final String label;

  /// Unit suffix rendered small beside the value.
  final String unit;

  /// Optional supporting line beneath the value.
  final String? caption;

  /// Optional leading glyph beside the label.
  final IconData? icon;

  final Color accentColor;

  /// Formats the value (defaults to a rounded integer).
  final String Function(num value)? valueFormatter;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      onTap: onTap,
      borderRadius: AppRadius.rMd,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.md + 1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13, color: accentColor),
                const SizedBox(width: AppSpacing.xs - 2),
              ],
              Text(label.toUpperCase(), style: AppTextStyles.eyebrow),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: AnimatedCounter(
                  value: value,
                  formatter: valueFormatter,
                  style: AppTextStyles.h2,
                ),
              ),
              const SizedBox(width: AppSpacing.xxs - 1),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(unit, style: AppTextStyles.bodySm),
              ),
            ],
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xs - 2),
            Text(caption!, style: AppTextStyles.captionSm),
          ],
        ],
      ),
    );
  }
}
