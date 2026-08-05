import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/home_controller.dart';

/// Home "Recent parking" card (`.recent`): a header with a "See all"
/// link over a short list of recent spots, each a pin tile + place /
/// detail + relative time.
class RecentParkingWidget extends StatelessWidget {
  const RecentParkingWidget({
    super.key,
    required this.items,
    this.onSeeAll,
    this.onItemTap,
  });

  final List<RecentParking> items;
  final VoidCallback? onSeeAll;
  final void Function(RecentParking item)? onItemTap;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent parking',
                  style: AppTextStyles.titleMd.copyWith(
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              ScaleTapAnimation(
                onTap: onSeeAll,
                child: Text(
                  'See all',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textLink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 1),
          for (var i = 0; i < items.length; i++)
            _RecentRow(
              item: items[i],
              showDivider: i != 0,
              onTap: onItemTap == null ? null : () => onItemTap!(items[i]),
            ),
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.item,
    required this.showDivider,
    this.onTap,
  });

  final RecentParking item;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.divider)),
              )
            : null,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppGradients.accentTile,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(color: const Color(0x408A9A5B)),
              ),
              child: const Icon(Icons.location_on,
                  size: 17, color: AppColors.textLink),
            ),
            const SizedBox(width: AppSpacing.sm + 1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    item.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.captionSm,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              item.when,
              style: AppTextStyles.captionSm.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
