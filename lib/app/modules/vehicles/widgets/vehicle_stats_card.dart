import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

/// The divided three-stat strip inside a vehicle card (`.vstats`):
/// sessions · average stay · distance walked back.
///
/// Generic enough to reuse for any "three numbers with captions" row;
/// pass any [stats].
class VehicleStatsCard extends StatelessWidget {
  const VehicleStatsCard({super.key, required this.stats});

  /// (value, caption) pairs — rendered as equal divided columns.
  final List<({String value, String caption})> stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.only(top: AppSpacing.sm + 2),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0)
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppColors.divider,
                ),
              Expanded(child: _Stat(stats[i])),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.stat);

  final ({String value, String caption}) stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          stat.value,
          style: AppTextStyles.titleMd.copyWith(
            fontSize: 16,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stat.caption.toUpperCase(),
          textAlign: TextAlign.center,
          style: AppTextStyles.micro.copyWith(letterSpacing: 0.9),
        ),
      ],
    );
  }
}
