import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import 'vehicle_type_ui.dart';

/// The "Add a vehicle" glass bottom sheet (`.sheet`): a type selector
/// (car / bike / bicycle), name + plate fields, and a save action.
///
/// Present it with [VehicleDetailsModal.show]; it reports the entered
/// vehicle via [onSave] and closes itself.
class VehicleDetailsModal extends StatefulWidget {
  const VehicleDetailsModal({super.key, required this.onSave});

  final void Function(VehicleType type, String name, String plate) onSave;

  /// Shows the modal as a spring-up glass bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required void Function(VehicleType type, String name, String plate) onSave,
  }) {
    return Get.bottomSheet(
      VehicleDetailsModal(onSave: onSave),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8C0F0C04),
    );
  }

  @override
  State<VehicleDetailsModal> createState() => _VehicleDetailsModalState();
}

class _VehicleDetailsModalState extends State<VehicleDetailsModal> {
  VehicleType _type = VehicleType.car;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _plate = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _save() {
    widget.onSave(_type, _name.text, _plate.text);
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(left: 10, right: 10, bottom: 10 + bottomInset),
      child: ClipRRect(
        borderRadius: AppRadius.rXl,
        child: BackdropFilter(
          filter: AppGlass.blurFilter(),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              22,
              14,
              22,
              26 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: AppColors.sheetSurface.withValues(alpha: 0.92),
              borderRadius: AppRadius.rXl,
              border: Border.all(color: AppColors.strokeHi),
              boxShadow: AppShadows.deep,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _grabHandle(),
                const SizedBox(height: 18),
                Text('Add a vehicle', style: AppTextStyles.h4.copyWith(fontSize: 20)),
                const SizedBox(height: AppSpacing.md),
                _TypeRow(
                  selected: _type,
                  onSelect: (t) => setState(() => _type = t),
                ),
                const SizedBox(height: AppSpacing.md),
                _Field(
                  label: 'Vehicle name',
                  hint: 'e.g. Honda Civic',
                  controller: _name,
                ),
                const SizedBox(height: AppSpacing.sm + 1),
                _Field(
                  label: 'License plate',
                  hint: 'e.g. ISB-1234',
                  controller: _plate,
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(label: 'Save to garage', onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grabHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4.5,
        decoration: BoxDecoration(
          color: AppColors.glass3,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({required this.selected, required this.onSelect});

  final VehicleType selected;
  final ValueChanged<VehicleType> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < VehicleType.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _TypeOption(
              type: VehicleType.values[i],
              selected: VehicleType.values[i] == selected,
              onTap: () => onSelect(VehicleType.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final VehicleType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      pressedScale: 0.95,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.ease,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.16)
              : AppColors.pressedWash,
          borderRadius: BorderRadius.circular(AppRadius.md - 4),
          border: Border.all(
            color: selected ? AppColors.accentStroke : AppColors.stroke,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              type.icon,
              size: 26,
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              type.label,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color:
                    selected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
  });

  final String label;
  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTextStyles.eyebrow.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          style: AppTextStyles.titleMd.copyWith(fontWeight: FontWeight.w500),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
