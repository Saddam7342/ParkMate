import 'package:get/get.dart';

import '../controllers/home_controller.dart';

/// Wires the Home screen's dependencies. Registered on the Home
/// [GetPage], so the controller is created lazily when the route is
/// entered and disposed when it is popped.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(HomeController.new);
  }
}
