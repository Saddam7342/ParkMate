import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_animations.dart';

/// ParkMate route transition — reproduces the prototype's view
/// change: incoming view fades in while translating up 16px and
/// scaling from 0.98; outgoing view fades while drifting up 10px.
///
/// Register once on GetMaterialApp:
///   customTransition: AppTransitions.route,
///   transitionDuration: AppTransitions.duration,
/// or per-route via GetPage(customTransition: ...).
class AppRouteTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter =
        CurvedAnimation(parent: animation, curve: AppAnimations.ease);
    final exit =
        CurvedAnimation(parent: secondaryAnimation, curve: AppAnimations.ease);

    return FadeTransition(
      opacity: enter,
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(exit),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02), // ≈16px on an 844px canvas
            end: Offset.zero,
          ).animate(enter),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1).animate(enter),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Shared defaults so every GetPage stays consistent.
abstract final class AppTransitions {
  static final CustomTransition route = AppRouteTransition();
  static const Duration duration = AppAnimations.pageTransition;

  /// Sheet-style routes (add-vehicle) spring up from the bottom.
  static const Transition sheet = Transition.downToUp;
}
