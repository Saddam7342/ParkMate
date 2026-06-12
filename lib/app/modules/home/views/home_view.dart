import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/home_controller.dart';
import '../widgets/widgets.dart';

/// Home screen — the app's landing tab. Lays the greeting, weather,
/// vehicle status, signature park orb, distance/timer widgets and
/// recent list over the living gradient background, with the floating
/// bottom navigation on top.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              _content(),
              Align(
                alignment: Alignment.bottomCenter,
                child: Obx(
                  () => BottomNavigation(
                    currentIndex: controller.navIndex.value,
                    onTap: controller.onNavTap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.xs,
        AppSpacing.screenH,
        AppSpacing.screenBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Greeting ──
          _stagger(
            0,
            GreetingSection(
              date: controller.greetingDate,
              greeting: controller.greetingWord,
              name: controller.greetingName,
              initial: controller.userInitial,
              onAvatarTap: controller.onAvatarPressed,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Weather pill ──
          _stagger(
            1,
            WeatherWidget(
              temperature: controller.temperature,
              summary: controller.weatherSummary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Vehicle status ──
          _stagger(
            2,
            Obx(
              () => VehicleStatusCard(
                status: controller.vehicleStatus,
                vehicleName: controller.vehicleName,
                location: controller.vehicleLocation,
                savedAgo: controller.savedAgo,
                onTap: controller.onVehicleCardPressed,
                onFindTap: controller.onFindPressed,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl + 2),

          // ── Signature park orb ──
          _stagger(
            3,
            ParkVehicleOrbButton(
              label: controller.orbLabel,
              hint: controller.orbHint,
              onPressed: controller.onParkPressed,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Distance + timer (asymmetric 1.18 : 0.95) ──
          _stagger(4, Obx(_widgetRow)),
          const SizedBox(height: AppSpacing.md + 2),

          // ── Recent parking ──
          _stagger(
            5,
            Obx(
              () => RecentParkingWidget(
                items: controller.recent,
                onSeeAll: controller.onSeeAllRecent,
                onItemTap: controller.onRecentPressed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _widgetRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 118,
            child: DistanceWidget(
              meters: controller.distanceMeters,
              caption: controller.distanceCaption,
              onTap: controller.onFindPressed,
            ),
          ),
          const SizedBox(width: AppSpacing.gridGap),
          // The timer sits slightly lower than the distance card — the
          // design's deliberate vertical rhythm (`translateY(10px)`).
          Expanded(
            flex: 95,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ParkingTimerWidget(
                progress: controller.timerProgress,
                timeLabel: controller.timerLabel,
                caption: controller.timerCaption,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Staggered slide-up entrance, mirroring the prototype's view-enter.
  Widget _stagger(int index, Widget child) {
    return SlideUpAnimation(
      delay: Duration(milliseconds: 60 * index),
      offset: 16,
      child: child,
    );
  }
}
