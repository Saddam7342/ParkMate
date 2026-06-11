import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The standard screen header used across ParkMate (`.shead`): a large
/// title with an optional subtitle on the left and an optional
/// trailing action (typically a [FloatingGlassButton]) on the right.
///
/// Also exposes [SectionHeader.eyebrow] for the small uppercase group
/// labels (`.eyebrow` / settings group titles).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.titleStyle,
    this.padding = EdgeInsets.zero,
  }) : _eyebrow = false;

  /// Small uppercase, wide-tracked section label.
  const SectionHeader.eyebrow(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.xxs,
      vertical: AppSpacing.xs,
    ),
  })  : subtitle = null,
        trailing = null,
        titleStyle = null,
        _eyebrow = true;

  final String title;
  final String? subtitle;

  /// Right-aligned action widget.
  final Widget? trailing;

  /// Overrides the default title style.
  final TextStyle? titleStyle;

  final EdgeInsetsGeometry padding;

  final bool _eyebrow;

  @override
  Widget build(BuildContext context) {
    if (_eyebrow) {
      return Padding(
        padding: padding,
        child: Text(title.toUpperCase(), style: AppTextStyles.eyebrow),
      );
    }

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: titleStyle ?? AppTextStyles.h1),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xxs + 1),
                  Text(subtitle!, style: AppTextStyles.bodySm),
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
  }
}
