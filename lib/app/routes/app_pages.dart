import 'package:get/get.dart';

import 'app_routes.dart';

export 'app_routes.dart';

/// ParkMate page registry.
///
/// Every screen registers exactly one GetPage here, pairing its view
/// with its binding so controllers are created lazily on navigation
/// and disposed when the route is popped.
///
/// Tab screens (Home, Find, History, Vehicles, Profile) live inside
/// the shell's IndexedStack and are switched by ShellController —
/// they are NOT pushed as routes. Full-screen flows (ParkingSaved,
/// AR navigation, paywall, …) are routed pages.
abstract final class AppPages {
  static const String initial = AppRoutes.shell;

  static final List<GetPage<dynamic>> routes = [
    // Screens are intentionally not implemented yet. As each module
    // lands, import core/animation/app_transitions.dart and register
    // it following this template:
    //
    // GetPage(
    //   name: AppRoutes.shell,
    //   page: () => const ShellView(),
    //   binding: ShellBinding(),
    //   customTransition: AppTransitions.route,
    //   transitionDuration: AppTransitions.duration,
    // ),
    // GetPage(
    //   name: AppRoutes.parkingSaved,
    //   page: () => const ParkingSavedView(),
    //   binding: ParkingSavedBinding(),
    //   customTransition: AppTransitions.route,
    //   transitionDuration: AppTransitions.duration,
    // ),
  ];
}
