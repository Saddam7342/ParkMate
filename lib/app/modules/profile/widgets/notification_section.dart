import 'package:flutter/material.dart';

import 'settings_section.dart';

/// A notification toggle row spec.
typedef ToggleSetting = ({
  IconData icon,
  Color color,
  String label,
  String sub,
  bool value,
  ValueChanged<bool> onChanged,
});

/// The "Notifications" group (`.setgroup`): a list of labelled toggle
/// rows. Wrap in an `Obx` so the switches reflect live state.
class NotificationSection extends StatelessWidget {
  const NotificationSection({super.key, required this.items});

  final List<ToggleSetting> items;

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Notifications',
      rows: [
        for (final s in items)
          SettingTile(
            icon: s.icon,
            iconColor: s.color,
            label: s.label,
            sub: s.sub,
            trailing: Switch(value: s.value, onChanged: s.onChanged),
          ),
      ],
    );
  }
}
