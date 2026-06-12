import 'package:get/get.dart';

/// Owns the active tab for the app [ShellView].
///
/// Tabs are lazily materialised: a tab's view (and therefore its
/// controller and any sensor/permission work) is only built the first
/// time it is [isVisited]. Once built it stays alive in the
/// IndexedStack, so scroll position and state are preserved.
class ShellController extends GetxController {
  static const int home = 0;
  static const int find = 1;
  static const int history = 2;
  static const int vehicles = 3;
  static const int profile = 4;
  static const int tabCount = 5;

  final RxInt currentIndex = home.obs;
  final Set<int> _visited = {home};

  bool isVisited(int index) => _visited.contains(index);

  void changeTab(int index) {
    if (index < 0 || index >= tabCount) return;
    _visited.add(index);
    currentIndex.value = index;
  }
}
