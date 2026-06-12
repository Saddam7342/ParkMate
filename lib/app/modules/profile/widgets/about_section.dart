import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

import 'settings_section.dart';

/// An about row spec. A null [value] renders a chevron-only row.
typedef AboutItem = ({
  IconData icon,
  Color color,
  String label,
  String? value,
  VoidCallback onTap,
});

/// The "About" group (`.setgroup`) plus the app footer (`.about-foot`).
class AboutSection extends StatelessWidget {
  const AboutSection({
    super.key,
    required this.items,
    required this.footerLine,
  });

  final List<AboutItem> items;
  final String footerLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsSection(
          title: 'About',
          rows: [
            for (final a in items)
              SettingTile(
                icon: a.icon,
                iconColor: a.color,
                label: a.label,
                onTap: a.onTap,
                trailing: SettingValue(value: a.value),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Footer(line: footerLine),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Text.rich(
        TextSpan(
          style: AppTextStyles.captionSm.copyWith(height: 1.8),
          children: [
            TextSpan(text: '$line\n'),
            TextSpan(
              text: 'ParkMate',
              style: AppTextStyles.captionSm.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                height: 1.8,
              ),
            ),
            const TextSpan(text: ' · © 2026'),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
