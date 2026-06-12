import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/parking_saved_controller.dart';
import '../widgets/widgets.dart';

/// Parking Saved confirmation screen — shown after a spot is saved.
/// A success hero over the saved location, the captured photo + voice
/// note, and the "Take Me Back" / "Done" actions pinned to the bottom.
class ParkingSavedView extends GetView<ParkingSavedController> {
  const ParkingSavedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  AppSpacing.md,
                  AppSpacing.screenH,
                  AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _hero(),
                        const SizedBox(height: AppSpacing.xl - 2),
                        FadeInAnimation(
                          delay: const Duration(milliseconds: 250),
                          child: Obx(
                            () => ParkingLocationCard(
                              placeName: controller.placeName,
                              address: controller.address,
                              savedAt: controller.savedAt,
                              floor: controller.floor,
                              slot: controller.slot,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gridGap),
                        FadeInAnimation(
                          delay: const Duration(milliseconds: 350),
                          child: _mediaRow(),
                        ),
                        const Spacer(),
                        const SizedBox(height: AppSpacing.xl),
                        _ctaGroup(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _hero() {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        const SuccessAnimation(),
        const SizedBox(height: AppSpacing.md + 2),
        FadeInAnimation(
          delay: const Duration(milliseconds: 200),
          child: Text(
            controller.successTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.h2,
          ),
        ),
        const SizedBox(height: 7),
        FadeInAnimation(
          delay: const Duration(milliseconds: 280),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              controller.successMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _mediaRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 125,
            child: Obx(
              () => ParkingPhotoCard(
                levelLabel: controller.photoLevel,
                slotLabel: controller.photoSlot,
                imagePath: controller.photoPath,
                onTap: controller.capturePhoto,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            flex: 100,
            child: Obx(
              () => VoiceNoteCard(
                playing: controller.isPlaying.value,
                recording: controller.isRecording.value,
                hasNote: controller.hasVoice,
                duration: controller.voiceDuration,
                onToggle: controller.toggleVoice,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ctaGroup() {
    return Column(
      children: [
        TakeMeBackButton(onPressed: controller.onTakeMeBack),
        const SizedBox(height: AppSpacing.ctaGap),
        ScaleTapAnimation(
          onTap: controller.onDone,
          child: GlassContainer(
            width: double.infinity,
            blur: AppGlass.blurLight,
            borderRadius: AppRadius.rMd,
            shadows: const [],
            padding: AppSpacing.buttonPadding,
            alignment: Alignment.center,
            child: Text(
              'Done',
              style: AppTextStyles.button
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
