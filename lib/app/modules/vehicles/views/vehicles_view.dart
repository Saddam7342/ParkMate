import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/vehicles_controller.dart';
import '../widgets/widgets.dart';

/// Vehicles ("My garage") screen — the user's vehicles with stats, an
/// add action, and an emergency-information card.
class VehiclesView extends GetView<VehiclesController> {
  const VehiclesView({super.key});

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
                    subtitle: controller.subtitle,
                    trailing: FloatingGlassButton.icon(
                      onTap: () => _openAddSheet(context),
                      child: const Icon(Icons.add,
                          size: 18, color: AppColors.textLink),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Obx(() => _body(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (controller.isEmpty) {
      return EmptyVehicleState(onAdd: () => _openAddSheet(context));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < controller.vehicles.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.listGap + 1),
            child: SlideUpAnimation(
              delay: Duration(milliseconds: 50 * i),
              offset: 14,
              child: VehicleCard(
                vehicle: controller.vehicles[i],
                sessions: controller.sessionsFor(controller.vehicles[i].id),
                onOptions: () =>
                    controller.onVehicleOptions(controller.vehicles[i]),
              ),
            ),
          ),
        AddVehicleButton(onTap: () => _openAddSheet(context)),
        const SizedBox(height: AppSpacing.md + 2),
        _EmergencyCard(items: controller.emergencyItems),
      ],
    );
  }

  void _openAddSheet(BuildContext context) {
    VehicleDetailsModal.show(context, onSave: controller.addVehicle);
  }
}

/// The emergency-information card (`.emg-card`), driven by the default
/// vehicle.
class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.items});

  final List<EmergencyItem> items;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 17, color: AppColors.dangerLight),
              const SizedBox(width: 9),
              Text(
                'Emergency information',
                style: AppTextStyles.titleMd.copyWith(letterSpacing: -0.2),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 1),
          for (final item in items)
            _EmergencyRow(label: item.label, value: item.value),
        ],
      ),
    );
  }
}

class _EmergencyRow extends StatelessWidget {
  const _EmergencyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodySm.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
