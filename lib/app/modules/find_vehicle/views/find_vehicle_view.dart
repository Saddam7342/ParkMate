import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/find_vehicle_controller.dart';
import '../widgets/widgets.dart';

/// Find Vehicle screen — a live compass guiding the user back to their
/// car, with distance, walking ETA, turn-by-turn hint, AR navigation
/// and external map hand-offs.
class FindVehicleView extends GetView<FindVehicleController> {
  const FindVehicleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.xs,
              AppSpacing.screenH,
              AppSpacing.screenBottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(
                  () => SectionHeader(
                    title: controller.title,
                    subtitle: controller.subtitle.value,
                    trailing: FloatingGlassButton.icon(
                      onTap: controller.onBack,
                      child: const Icon(Icons.chevron_left,
                          size: 22, color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                // No active spot (e.g. the session was just completed) →
                // a clear empty state instead of stale guidance.
                Obx(
                  () => controller.hasSpot
                      ? _guidance(context)
                      : _emptyState(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: EmptyStateWidget(
        illustration: const Beacon(size: 108, mood: BeaconMood.resting),
        title: 'No active parking',
        message: "You haven't saved a parking spot yet. Tap the orb on "
            'Home to drop a pin, then come back to navigate to it.',
        action: PrimaryButton(
          label: 'Back to Home',
          icon: Icons.home_rounded,
          expand: false,
          onPressed: controller.onBack,
        ),
      ),
    );
  }

  Widget _guidance(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Live compass + stats ──
        FadeInAnimation(
                  child: Obx(() {
                    final heading = controller.headingDeg.value;
                    final rel = controller.relativeBearingDeg;
                    return Column(
                      children: [
                        // scaleDown so the fixed-size compass never
                        // overflows on narrow (≤320dp) screens.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: CompassWidget(
                            headingDeg: heading,
                            relativeBearingDeg: rel,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DistanceCounter(meters: controller.distanceMeters.value),
                        const SizedBox(height: 7),
                        DirectionArrow(
                          relativeBearingDeg: rel,
                          label: controller.directionLabel,
                        ),
                        const SizedBox(height: AppSpacing.md - 1),
                        WalkingEtaCard(etaMinutes: controller.etaMinutes),
                      ],
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.md + 2),

                // ── Turn-by-turn hint ──
                SlideUpAnimation(
                  delay: const Duration(milliseconds: 120),
                  child: Obx(
                    () => _TurnByTurnCard(
                      instruction: controller.turnInstruction,
                      detail: controller.turnDetail,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // ── Actions ──
                SlideUpAnimation(
                  delay: const Duration(milliseconds: 200),
                  child: ARNavigationButton(onPressed: controller.onStartAr),
                ),
                const SizedBox(height: AppSpacing.ctaGap),
                SlideUpAnimation(
                  delay: const Duration(milliseconds: 280),
                  child: NavigationOptionsCard(onSelected: controller.onMapOption),
                ),
                const SizedBox(height: AppSpacing.md),

                // ── "I can see my vehicle" ──
                Center(
                  child: ScaleTapAnimation(
                    onTap: controller.onFound,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        'I Found My Vehicle',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textTertiary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
      ],
    );
  }
}

/// The live turn-by-turn card (`.nav-card`): a directional glyph, the
/// next instruction and a pulsing LIVE indicator.
class _TurnByTurnCard extends StatelessWidget {
  const _TurnByTurnCard({required this.instruction, required this.detail});

  final String instruction;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppGradients.cyanTile,
              borderRadius: BorderRadius.circular(AppRadius.iconButton),
              border: Border.all(color: AppColors.cyanStroke),
            ),
            child: const Icon(Icons.turn_right_rounded,
                size: 20, color: AppColors.cyan),
          ),
          const SizedBox(width: AppSpacing.sm + 1),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(instruction, style: AppTextStyles.titleMd.copyWith(fontSize: 14.5)),
                const SizedBox(height: 2),
                Text(detail, style: AppTextStyles.captionSm),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PulsingDot(),
              const SizedBox(width: 6),
              Text(
                'LIVE',
                style: AppTextStyles.micro.copyWith(
                  color: AppColors.successLight,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
