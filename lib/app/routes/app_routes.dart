/// ParkMate route names — single source of truth.
///
/// Navigate only via these constants: Get.toNamed(AppRoutes.findVehicle).
/// Never pass raw strings to the router.
abstract final class AppRoutes {
  /// Root shell hosting the floating bottom nav + tab views.
  static const String shell = '/';

  // ───────────────────────── Tabs (inside shell) ──────────────────
  static const String home = '/home';
  static const String findVehicle = '/find-vehicle';
  static const String history = '/history';
  static const String vehicles = '/vehicles';
  static const String profile = '/profile';

  // ───────────────────────── Full-screen flows ────────────────────
  /// Animated brand splash — the app's entry route.
  static const String splash = '/splash';

  /// First-launch storytelling onboarding.
  static const String onboarding = '/onboarding';

  /// Confirmation screen after the orb saves a spot.
  static const String parkingSaved = '/parking-saved';

  // Future flows reserve their names here (scales to 50+ screens):
  // static const String parkingDetail = '/parking-detail';
  // static const String addVehicle = '/add-vehicle';
  // static const String arNavigation = '/ar-navigation';
  // static const String proPaywall = '/pro';
  // static const String settingsNavigation = '/settings/navigation';
}
