import 'package:get/get.dart';

import '../../find_vehicle/controllers/find_vehicle_controller.dart';
import '../../history/controllers/history_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/shell_controller.dart';

/// Wires the shell and all four tab controllers.
///
/// The [ShellController] is created eagerly; tab controllers are
/// `lazyPut` so each is instantiated only when its tab is first opened
/// (e.g. Find Vehicle requests GPS only when the user visits it, not at
/// launch).
class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ShellController>(ShellController());
    Get.lazyPut<HomeController>(HomeController.new);
    Get.lazyPut<FindVehicleController>(FindVehicleController.new);
    Get.lazyPut<HistoryController>(HistoryController.new);
    Get.lazyPut<ProfileController>(ProfileController.new);
  }
}
