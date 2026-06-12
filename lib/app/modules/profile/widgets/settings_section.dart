import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// A grouped settings block (`.setgroup`): an uppercase eyebrow label
/// over a glass card whose [rows] are separated by hairline dividers.
///
/// The generic container the other Profile sections are built on.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, AppSpacing.xs + 2),
          child: Text(title.toUpperCase(), style: AppTextStyles.eyebrow),
        ),
        LiquidGlassCard(
          padding: EdgeInsets.zero,
          borderRadius: AppRadius.rMd,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, thickness: 1, color: AppColors.divider),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A single settings row (`.setrow`): a tinted icon tile, a label with
/// an optional sub-line, and a trailing widget (a switch, a value, or a
/// chevron). Tappable when [onTap] is provided.
class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.sub,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.glass,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.stroke),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.sm + 1),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppTextStyles.body),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub!,
                    style: AppTextStyles.captionSm.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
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
    );

    if (onTap == null) return row;
    return ScaleTapAnimation(onTap: onTap, pressedScale: 0.99, child: row);
  }
}

/// Trailing value + chevron for tappable preference/about rows
/// (`.sval`). Pass a null [value] for a chevron-only row.
class SettingValue extends StatelessWidget {
  const SettingValue({super.key, this.value});

  final String? value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null)
          Text(
            value!,
            style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
          ),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.textTertiary),
      ],
    );
  }
}
