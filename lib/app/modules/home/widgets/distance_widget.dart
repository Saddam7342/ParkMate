import 'package:flutter/material.dart';

import 'package:parkmate/app/widgets/widgets.dart';

/// Home "Distance" widget (`.widget.dist`): how far away the vehicle
/// is, with a walking-time caption. Wraps the shared [DistanceCard].
class DistanceWidget extends StatelessWidget {
  const DistanceWidget({
    super.key,
    required this.meters,
    required this.caption,
    this.onTap,
  });

  final num meters;
  final String caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DistanceCard(
      value: meters,
      caption: caption,
      icon: Icons.near_me,
      onTap: onTap,
    );
  }
}
