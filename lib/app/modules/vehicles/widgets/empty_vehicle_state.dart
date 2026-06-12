import 'package:flutter/material.dart';

import 'package:parkmate/app/widgets/widgets.dart';

import 'add_vehicle_button.dart';

/// Empty-garage state: a glyph, copy, and an [AddVehicleButton] action.
/// Wraps the shared [EmptyStateWidget].
class EmptyVehicleState extends StatelessWidget {
  const EmptyVehicleState({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.garage_outlined,
      title: 'Your garage is empty',
      message: 'Add a vehicle to start saving parking spots for it.',
      action: AddVehicleButton(onTap: onAdd),
    );
  }
}
