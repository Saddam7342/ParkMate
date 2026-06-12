import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// One external-navigation choice.
class NavOption {
  const NavOption({required this.label, required this.icon, required this.color});

  final String label;
  final IconData icon;
  final Color color;
}

/// The external map options (`.maps-row`): a row of glass tiles for
/// handing off to walking directions, Google Maps or Apple Maps.
///
/// Self-contained — it ships the three default options and reports the
/// chosen label via [onSelected].
class NavigationOptionsCard extends StatelessWidget {
  const NavigationOptionsCard({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  static const List<NavOption> _options = [
    NavOption(
        label: 'Walking',
        icon: Icons.directions_walk_rounded,
        color: AppColors.textLink),
    NavOption(
        label: 'Google Maps',
        icon: Icons.location_on,
        color: AppColors.successLight),
    NavOption(
        label: 'Apple Maps',
        icon: Icons.map_outlined,
        color: AppColors.textLinkSoft),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _options.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _OptionTile(
              option: _options[i],
              onTap: () => onSelected(_options[i].label),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.onTap});

  final NavOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      onTap: onTap,
      pressedScale: 0.92,
      blur: AppGlass.blurLight,
      borderRadius: BorderRadius.circular(AppRadius.md - 4),
      shadows: const [],
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(option.icon, size: 21, color: option.color),
          const SizedBox(height: 7),
          Text(
            option.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
