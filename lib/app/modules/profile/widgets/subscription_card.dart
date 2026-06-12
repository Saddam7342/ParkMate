import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The Pro upsell card (`.pro-card`): an accent-tinted glass panel with
/// a tag, headline, blurb and a light "try free" button.
class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({
    super.key,
    required this.tag,
    required this.title,
    required this.body,
    required this.cta,
    required this.onPressed,
  });

  final String tag;
  final String title;
  final String body;
  final String cta;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      fillColor: AppColors.accent.withValues(alpha: 0.10),
      strokeColor: AppColors.accentStroke,
      sheen: true,
      innerHighlight: true,
      padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: AppColors.accentStroke),
            ),
            child: Text(
              tag,
              style: AppTextStyles.micro.copyWith(
                fontSize: 10.5,
                letterSpacing: 1.2,
                color: AppColors.proTag,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Text(title, style: AppTextStyles.h4.copyWith(fontSize: 19)),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: Text(
              body,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary.withValues(alpha: 0.8),
              ),
            ),
          ),
          const SizedBox(height: 15),
          ScaleTapAnimation(
            onTap: onPressed,
            pressedScale: 0.92,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.onAccent,
                borderRadius: BorderRadius.circular(AppRadius.iconButton),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    offset: Offset(0, 10),
                    blurRadius: 24,
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: Text(
                cta,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.onLight,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
