import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

import '../controllers/history_controller.dart';

/// The horizontally-scrolling filter row (`.filters`). Highlights the
/// [selectedKey] and reports taps via [onSelected].
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.filters,
    required this.selectedKey,
    required this.onSelected,
  });

  final List<HistoryFilter> filters;
  final String selectedKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _Chip(
          label: filters[i].label,
          selected: filters[i].key == selectedKey,
          onTap: () => onSelected(filters[i].key),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.ease,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.chipActive : null,
          color: selected ? null : AppColors.glass,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected
                ? AppColors.accentStroke
                : AppColors.stroke,
          ),
          boxShadow: selected ? AppShadows.accentGlowSm : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
