import 'package:flutter/material.dart';

import 'package:parkmate/app/widgets/widgets.dart';

/// "Take Me Back" CTA on the Parking Saved screen — a thin alias over
/// the shared [PrimaryButton].
class TakeMeBackButton extends StatelessWidget {
  const TakeMeBackButton({
    super.key,
    required this.onPressed,
    this.label = 'Take Me Back',
    this.icon = Icons.near_me,
  });

  final VoidCallback onPressed;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(label: label, icon: icon, onPressed: onPressed);
  }
}
