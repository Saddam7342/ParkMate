import 'package:get/get.dart';

import '../controllers/profile_controller.dart';

/// Wires the Profile screen's controller. Registered on its [GetPage]
/// so it is created on entry and disposed on pop.
class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(ProfileController.new);
  }
}
