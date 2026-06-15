import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

/// Home header (`.home-top`): a date eyebrow over the greeting.
class GreetingSection extends StatelessWidget {
  const GreetingSection({
    super.key,
    required this.date,
    required this.greeting,
  });

  final String date;
  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          date,
          style: AppTextStyles.bodySm.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(greeting, style: AppTextStyles.greeting),
      ],
    );
  }
}
