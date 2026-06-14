import 'package:get/get.dart';

import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/routes/app_routes.dart';

/// Splash view-model: once the brand animation finishes, route to
/// onboarding on first launch, otherwise straight into the app shell.
class SplashController extends GetxController {
  final SettingsRepository _settings = Get.find();

  void proceed() {
    Get.offAllNamed<void>(
      _settings.onboarded ? AppRoutes.shell : AppRoutes.onboarding,
    );
  }
}
