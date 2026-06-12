import 'package:get/get.dart';

import '../core/animation/app_transitions.dart';
import '../modules/parking_saved/bindings/parking_saved_binding.dart';
import '../modules/parking_saved/views/parking_saved_view.dart';
import '../modules/shell/bindings/shell_binding.dart';
import '../modules/shell/views/shell_view.dart';
import 'app_routes.dart';

export 'app_routes.dart';

/// ParkMate page registry.
///
/// The app is a single [ShellView] route hosting the five tabs behind a
/// persistent bottom navigation. Tabs are NOT separate routes — they
/// are switched by `ShellController`. Only full-screen flows that should
/// cover the tabs (Parking Saved, and later AR / paywall) are routed.
abstract final class AppPages {
  static const String initial = AppRoutes.shell;

  static final List<GetPage<dynamic>> routes = [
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
