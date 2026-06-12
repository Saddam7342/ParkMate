import 'package:get/get.dart';

import '../core/animation/app_transitions.dart';
import '../modules/find_vehicle/bindings/find_vehicle_binding.dart';
import '../modules/find_vehicle/views/find_vehicle_view.dart';
import '../modules/history/bindings/history_binding.dart';
import '../modules/history/views/history_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/parking_saved/bindings/parking_saved_binding.dart';
import '../modules/parking_saved/views/parking_saved_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/vehicles/bindings/vehicles_binding.dart';
import '../modules/vehicles/views/vehicles_view.dart';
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
  /// Home is the entry point until the tab shell is built.
  static const String initial = AppRoutes.home;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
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
    GetPage(
      name: AppRoutes.findVehicle,
      page: () => const FindVehicleView(),
      binding: FindVehicleBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
    GetPage(
      name: AppRoutes.vehicles,
      page: () => const VehiclesView(),
      binding: VehiclesBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    ),
    // The tab shell registers here next to host these five tab screens
    // behind the floating bottom navigation.
  ];
}
