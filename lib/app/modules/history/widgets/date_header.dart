import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

/// A date-group divider in the timeline (`.dgroup`): an uppercase label
/// trailed by a fading hairline rule.
class DateHeader extends StatelessWidget {
  const DateHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, AppSpacing.xs, 4, AppSpacing.xs + 2),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: AppTextStyles.eyebrow.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: SizedBox(
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x1FFFFFFF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
