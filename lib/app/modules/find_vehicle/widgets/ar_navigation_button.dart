import 'package:flutter/material.dart';

import 'package:parkmate/app/widgets/widgets.dart';

/// "Start AR Navigation" CTA (`.btn.primary#arBtn`) — the shared
/// [PrimaryButton] with an AR glyph.
class ARNavigationButton extends StatelessWidget {
  const ARNavigationButton({
    super.key,
    required this.onPressed,
    this.label = 'Start AR Navigation',
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: label,
      icon: Icons.view_in_ar_rounded,
      onPressed: onPressed,
    );
  }
}
