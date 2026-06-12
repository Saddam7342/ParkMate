import 'package:flutter/material.dart';

import '../../core/animation/app_animations.dart';
import '../../core/theme/app_theme.dart';

/// One destination in a [GlassBottomNavigation].
class GlassNavItem {
  const GlassNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  /// Icon shown when the item is inactive.
  final IconData icon;

  /// Icon shown when the item is active (defaults to [icon]).
  final IconData? activeIcon;

  /// Caption under the icon.
  final String label;
}

/// The floating frosted-glass dock at the bottom of the app shell.
///
/// Purely presentational — it renders [items], highlights
/// [currentIndex], and reports taps via [onTap]. It holds no routing
/// logic, so the host (a shell controller) owns which tab is active.
class GlassBottomNavigation extends StatelessWidget {
  const GlassBottomNavigation({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.activeColor = AppColors.navActive,
    this.inactiveColor = AppColors.textTertiary,
    this.margin = const EdgeInsets.all(AppSpacing.navMargin),
    this.height = AppSpacing.navHeight,
  })  : assert(items.length >= 2, 'Need at least two destinations');

  final List<GlassNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color activeColor;
  final Color inactiveColor;
  final EdgeInsetsGeometry margin;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          borderRadius: AppRadius.rNav,
          boxShadow: AppShadows.deep,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.rNav,
          child: BackdropFilter(
            filter: AppGlass.blurFilter(),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.navSurface.withValues(alpha: 0.72),
                borderRadius: AppRadius.rNav,
                border: Border.all(color: AppColors.strokeHi),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavButton(
                        item: items[i],
                        selected: i == currentIndex,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final GlassNavItem item;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color =
        widget.selected ? widget.activeColor : widget.inactiveColor;
    final icon = widget.selected
        ? (widget.item.activeIcon ?? widget.item.icon)
        : widget.item.icon;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1,
        duration: AppAnimations.press,
        curve: AppAnimations.spring,
        child: SizedBox(
          width: 60,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSlide(
                offset: widget.selected
                    ? const Offset(0, -0.05)
                    : Offset.zero,
                duration: AppAnimations.press,
                curve: AppAnimations.spring,
                child: Icon(icon, size: 21, color: color),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                widget.item.label,
                style: AppTextStyles.navLabel.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
