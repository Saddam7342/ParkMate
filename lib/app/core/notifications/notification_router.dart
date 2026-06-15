import 'package:get/get.dart';

import '../../data/repositories/parking_repository.dart';
import '../../data/services/notification_service.dart';
import '../../modules/shell/controllers/shell_controller.dart';
import '../../routes/app_routes.dart';

/// Handles taps on the active-parking notification while the app is
/// running. Wired to [NotificationService.onAction] in `main()`.
///
/// Cold launches (app was terminated) are handled separately by the
/// splash flow via [NotificationService.pendingLaunchAction].
Future<void> onNotificationAction(String? actionId) async {
  if (actionId == NotificationService.actionFoundIt) {
    if (Get.isRegistered<ParkingRepository>()) {
      final repo = Get.find<ParkingRepository>();
      final spot = repo.current().valueOrNull;
      if (spot != null) await repo.complete(spot);
    }
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().cancelActiveParking();
    }
    _openTab(ShellController.home);
    return;
  }
  // "Take me to the car" or a plain body tap → wayfinding.
  _openTab(ShellController.find);
}

void _openTab(int tab) {
  if (Get.isRegistered<ShellController>()) {
    Get.find<ShellController>().changeTab(tab);
  } else {
    ShellController.initialTab = tab;
    Get.offAllNamed<void>(AppRoutes.shell);
  }
}
