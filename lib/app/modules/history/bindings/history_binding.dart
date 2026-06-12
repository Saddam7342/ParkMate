import 'package:get/get.dart';

import '../controllers/history_controller.dart';

/// Wires the History screen's controller. Registered on its [GetPage]
/// so it is created on entry and disposed on pop.
class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HistoryController>(HistoryController.new);
  }
}
