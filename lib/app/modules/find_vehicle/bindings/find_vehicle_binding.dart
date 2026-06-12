import 'package:get/get.dart';

import '../controllers/find_vehicle_controller.dart';

/// Wires the Find Vehicle screen's controller. Registered on its
/// [GetPage] so it is created on entry and disposed (cancelling the
/// simulation timer) on pop.
class FindVehicleBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FindVehicleController>(FindVehicleController.new);
  }
}
