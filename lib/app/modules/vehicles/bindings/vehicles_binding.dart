import 'package:get/get.dart';

import '../controllers/vehicles_controller.dart';

/// Wires the Vehicles screen's controller. Registered on its [GetPage]
/// so it is created on entry and disposed on pop.
class VehiclesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehiclesController>(VehiclesController.new);
  }
}
