import 'package:get/get.dart';

import '../core/animation/app_transitions.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/parking_saved/bindings/parking_saved_binding.dart';
import '../modules/parking_saved/views/parking_saved_view.dart';
import '../modules/shell/bindings/shell_binding.dart';
import '../modules/shell/views/shell_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import 'app_routes.dart';

export 'app_routes.dart';

/// ParkMate page registry.
///
/// The app boots into the animated [SplashView], which routes to
/// onboarding (first launch) or the [ShellView] shell hosting the four
/// tabs behind a persistent bottom navigation. Tabs are NOT separate
/// routes — they are switched by `ShellController`. Only full-screen
/// flows that should cover the tabs are routed.
abstract final class AppPages {
  static const String initial = AppRoutes.splash;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
    GetPage(
      name: AppRoutes.shell,
      page: () => const ShellView(),
      binding: ShellBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
    GetPage(
      name: AppRoutes.parkingSaved,
      page: () => const ParkingSavedView(),
      binding: ParkingSavedBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
  ];
}
