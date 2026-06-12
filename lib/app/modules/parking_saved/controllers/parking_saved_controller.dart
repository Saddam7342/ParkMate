import 'package:get/get.dart';

import 'package:parkmate/app/core/utils/formatters.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/modules/shell/controllers/shell_controller.dart';

/// Parking Saved view-model — reads the just-saved [ParkingSpot] from
/// the repository and presents it (place name, time, floor/slot).
///
/// The workflow is intentionally lightweight: location + timestamp only.
class ParkingSavedController extends GetxController {
  final ParkingRepository _parking = Get.find();

  final Rxn<ParkingSpot> spot = Rxn<ParkingSpot>();

  // Static confirmation copy (not data).
  final String successTitle = 'Parking location secured';
  final String successMessage =
      "Your spot is pinned. Wander freely — we'll bring you back.";

  @override
  void onInit() {
    super.onInit();
    spot.value = _parking.current().valueOrNull;
  }

  // ─────────────────────────── Display ───────────────────────────
  String get placeName => spot.value?.displayPlace ?? 'No saved spot';
  String get address => spot.value?.displayAddress ?? '';
  String get savedAt =>
      spot.value == null ? '—' : formatClock(spot.value!.savedAt);
  String get floor => spot.value?.floor ?? '—';
  String get slot => spot.value?.slot ?? '—';

  // ───────────────────────── Navigation ──────────────────────────
  /// Returns to the shell and switches to the Find tab.
  void onTakeMeBack() {
    Get.back<void>();
    if (Get.isRegistered<ShellController>()) {
      Get.find<ShellController>().changeTab(ShellController.find);
    }
  }

  void onDone() => Get.back<void>();
}
