import 'package:flutter/material.dart';

import 'package:parkmate/app/widgets/widgets.dart';

/// Home parking-timer widget (`.widget.timer`): a progress ring with a
/// percentage and the remaining time. Wraps the shared
/// [ParkingTimerCard].
class ParkingTimerWidget extends StatelessWidget {
  const ParkingTimerWidget({
    super.key,
    required this.progress,
    required this.timeLabel,
    required this.caption,
    this.onTap,
  });

  /// Fraction of time remaining (0–1).
  final double progress;
  final String timeLabel;
  final String caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ParkingTimerCard(
      progress: progress,
      timeLabel: timeLabel,
      caption: caption,
      onTap: onTap,
    );
  }
}
