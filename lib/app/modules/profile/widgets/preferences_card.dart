import 'package:flutter/material.dart';

import 'settings_section.dart';

/// A preference row spec (a label with a value + chevron).
typedef PreferenceSetting = ({
  IconData icon,
  Color color,
  String label,
  String value,
  VoidCallback onTap,
});

/// The "Parking preferences" group (`.setgroup`): tappable rows that
/// each show a current value and a chevron.
class PreferencesCard extends StatelessWidget {
  const PreferencesCard({super.key, required this.items});

  final List<PreferenceSetting> items;

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Parking preferences',
      rows: [
        for (final p in items)
          SettingTile(
            icon: p.icon,
            iconColor: p.color,
            label: p.label,
            onTap: p.onTap,
            trailing: SettingValue(value: p.value),
          ),
      ],
    );
  }
}
