import 'package:flutter/material.dart';

import 'package:parkmate/app/widgets/widgets.dart';

/// The app's floating bottom navigation (`.bnav`) for the Home screen.
///
/// Configures the five ParkMate destinations and reports taps via
/// [onTap]. Routing belongs to the shell, so this only reflects the
/// selected [currentIndex] — no navigation logic lives here.
class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<GlassNavItem> _items = [
    GlassNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    GlassNavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Find'),
    GlassNavItem(icon: Icons.history, label: 'History'),
    GlassNavItem(
        icon: Icons.directions_car_outlined,
        activeIcon: Icons.directions_car,
        label: 'Garage'),
    GlassNavItem(
        icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassBottomNavigation(
      items: _items,
      currentIndex: currentIndex,
      onTap: onTap,
    );
  }
}
