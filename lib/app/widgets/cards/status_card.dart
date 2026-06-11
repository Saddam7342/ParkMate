import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../feedback/pulsing_dot.dart';
import 'liquid_glass_card.dart';

/// A summary card headed by a live status pill — the design's vehicle
/// status block (`Parked · Safe`, a title, a location line and a
/// trailing action).
///
/// Generic: the status [label], its [statusColor], the [title] /
/// [subtitle] copy, an optional [leading]/[trailing] and an optional
/// [footer] are all caller-supplied. No vehicle- or screen-specific
/// content lives here.
class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.statusLabel,
    required this.title,
    this.subtitle,
    this.statusColor = AppColors.success,
    this.statusTextColor = AppColors.successLight,
    this.showPulse = true,
    this.leading,
    this.trailing,
    this.footer,
    this.onTap,
  });

  /// Text inside the status pill (e.g. "Parked · Safe").
  final String statusLabel;

  /// Primary heading.
  final String title;

  /// Secondary line under the title (e.g. a location).
  final Widget? subtitle;

  /// Accent colour of the pill (and its pulsing dot).
  final Color statusColor;
  final Color statusTextColor;

  /// Show the animated live dot inside the pill.
  final bool showPulse;

  /// Optional leading widget (icon tile / thumbnail).
  final Widget? leading;

  /// Optional trailing action (e.g. an icon button).
  final Widget? trailing;

  /// Optional content below the main row (e.g. an illustration).
  final Widget? footer;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatusPill(
                      label: statusLabel,
                      color: statusColor,
                      textColor: statusTextColor,
                      showPulse: showPulse,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(title, style: AppTextStyles.h4),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      DefaultTextStyle.merge(
                        style: AppTextStyles.bodySm,
                        child: subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing!,
              ],
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.xs),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// The tinted, rounded status pill with an optional [PulsingDot].
class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.textColor,
    required this.showPulse,
  });

  final String label;
  final Color color;
  final Color textColor;
  final bool showPulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 1,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.rFull,
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulse) ...[
            PulsingDot(color: color),
            const SizedBox(width: AppSpacing.xs - 1),
          ],
          Text(
            label.toUpperCase(),
            style: AppTextStyles.statusPill.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
