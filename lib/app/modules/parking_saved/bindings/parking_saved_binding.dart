import 'package:get/get.dart';

import '../controllers/parking_saved_controller.dart';

/// Wires the Parking Saved screen's controller. Registered on its
/// [GetPage] so it is created on navigation and disposed on pop.
class ParkingSavedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParkingSavedController>(ParkingSavedController.new);
  }
}
