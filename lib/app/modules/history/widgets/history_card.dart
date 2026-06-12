import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/history_controller.dart';

/// A single parking session row (`.hcard`): a hued location thumbnail,
/// the place + meta + tags, and the duration.
class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.session, this.onTap});

  final HistorySession session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      onTap: onTap,
      borderRadius: AppRadius.rMd,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thumb(hue: session.hue),
          const SizedBox(width: AppSpacing.gridGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  session.place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMd.copyWith(fontSize: 14.5),
                ),
                const SizedBox(height: 3),
                Text(
                  session.meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionSm
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    _Tag('${session.tag} · ${session.kind.label}', vehicle: true),
                    const SizedBox(width: 6),
                    _Tag(session.durationSub),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                session.duration,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              const Text('parked', style: AppTextStyles.captionSm),
            ],
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.hue});

  final Color hue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.stroke),
        gradient: const RadialGradient(
          center: Alignment(0.0, -0.5),
          radius: 1.0,
          colors: [Color(0xFF27355E), Color(0xFF101729)],
        ),
      ),
      child: Center(
        child: Icon(Icons.location_on, size: 24, color: hue),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {this.vehicle = false});

  final String label;
  final bool vehicle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: vehicle ? AppColors.accent.withValues(alpha: 0.14) : AppColors.glass,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: vehicle ? AppColors.accentStroke : AppColors.stroke,
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.micro.copyWith(
          letterSpacing: 0,
          color: vehicle ? AppColors.textLinkSoft : AppColors.textSecondary,
        ),
      ),
    );
  }
}
