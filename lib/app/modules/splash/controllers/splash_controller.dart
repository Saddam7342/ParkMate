import 'package:get/get.dart';

import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/data/services/notification_service.dart';
import 'package:parkmate/app/modules/shell/controllers/shell_controller.dart';
import 'package:parkmate/app/routes/app_routes.dart';

/// Splash view-model: once the brand animation finishes, decide where to
/// go — honour a notification cold-launch, otherwise route to onboarding
/// (first launch) or straight into the app shell.
class SplashController extends GetxController {
  final ParkingRepository _parking = Get.find();
  final SettingsRepository _settings = Get.find();
  final NotificationService _notifications = Get.find();

  void proceed() {
    final pending = _notifications.pendingLaunchAction;
    _notifications.clearPendingLaunchAction();

    if (pending == NotificationService.actionFoundIt) {
      _completeAndGoHome();
      return;
    }
    if (pending != null) {
      // Launched from the notification (body tap or "Take me to the car").
      ShellController.initialTab = ShellController.find;
      Get.offAllNamed<void>(AppRoutes.shell);
      return;
    }

    Get.offAllNamed<void>(
      _settings.onboarded ? AppRoutes.shell : AppRoutes.onboarding,
    );
  }

  Future<void> _completeAndGoHome() async {
    final spot = _parking.current().valueOrNull;
    if (spot != null) await _parking.complete(spot);
    await _notifications.cancelActiveParking();
    Get.offAllNamed<void>(AppRoutes.shell);
  }
}
