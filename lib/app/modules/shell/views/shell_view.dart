import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/widgets/widgets.dart';

import '../../find_vehicle/views/find_vehicle_view.dart';
import '../../history/views/history_view.dart';
import '../../home/views/home_view.dart';
import '../controllers/shell_controller.dart';
import '../widgets/exit_confirm_sheet.dart';

/// The app shell — hosts the three tabs in a lazily-built [IndexedStack]
/// with a single persistent [GlassBottomNavigation] floating over them.
///
/// The nav bar stays visible across all tabs, the active tab updates
/// via [ShellController], and each tab's state is preserved because the
/// stack keeps built tabs alive.
class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  static const List<GlassNavItem> _items = [
    GlassNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    GlassNavItem(
        icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Find'),
    GlassNavItem(icon: Icons.history, label: 'History'),
  ];

  @override
  Widget build(BuildContext context) {
    // Intercept the system back gesture/button: from a secondary tab, jump
    // back to Home; from Home, confirm before leaving the app.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _handleBack(didPop),
      child: _scaffold(),
    );
  }

  Future<void> _handleBack(bool didPop) async {
    if (didPop) return;
    if (controller.currentIndex.value != ShellController.home) {
      controller.changeTab(ShellController.home);
      return;
    }
    if (await ExitConfirmSheet.show()) {
      await SystemNavigator.pop();
    }
  }

  Widget _scaffold() {
    return Scaffold(
      body: Obx(() {
        final index = controller.currentIndex.value;
        return Stack(
          children: [
            IndexedStack(
              index: index,
              children: List<Widget>.generate(
                ShellController.tabCount,
                (i) => controller.isVisited(i)
                    ? _tab(i)
                    : const SizedBox.shrink(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: GlassBottomNavigation(
                  items: _items,
                  currentIndex: index,
                  onTap: controller.changeTab,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _tab(int index) => switch (index) {
        ShellController.home => const HomeView(),
        ShellController.find => const FindVehicleView(),
        ShellController.history => const HistoryView(),
        _ => const SizedBox.shrink(),
      };
}
