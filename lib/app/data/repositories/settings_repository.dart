import '../services/storage_service.dart';

/// Persistence for user preferences and notification toggles over
/// [StorageService]. Plain getters/setters (no [Result]) — a missing
/// setting simply falls back to its default.
class SettingsRepository {
  SettingsRepository(this._storage);

  final StorageService _storage;

  static const _kExpiryReminders = 'notif_expiry';
  static const _kSmartDetection = 'notif_smart';
  static const _kStreetCleaning = 'notif_street';
  static const _kReminderLead = 'pref_reminder_lead';
  static const _kDefaultNavigation = 'pref_default_nav';
  static const _kUnits = 'pref_units';
  static const _kOnboarded = 'pref_onboarded';

  /// Whether first-launch onboarding has been completed.
  bool get onboarded =>
      _storage.readSetting<bool>(_kOnboarded, fallback: false) ?? false;
  set onboarded(bool v) => _storage.writeSetting(_kOnboarded, v);

  bool get expiryReminders =>
      _storage.readSetting<bool>(_kExpiryReminders, fallback: true) ?? true;
  set expiryReminders(bool v) => _storage.writeSetting(_kExpiryReminders, v);

  bool get smartDetection =>
      _storage.readSetting<bool>(_kSmartDetection, fallback: true) ?? true;
  set smartDetection(bool v) => _storage.writeSetting(_kSmartDetection, v);

  bool get streetCleaning =>
      _storage.readSetting<bool>(_kStreetCleaning, fallback: false) ?? false;
  set streetCleaning(bool v) => _storage.writeSetting(_kStreetCleaning, v);

  /// Minutes before expiry to fire the reminder.
  int get reminderLeadMinutes =>
      _storage.readSetting<int>(_kReminderLead, fallback: 15) ?? 15;
  set reminderLeadMinutes(int v) => _storage.writeSetting(_kReminderLead, v);

  String get defaultNavigation =>
      _storage.readSetting<String>(_kDefaultNavigation,
          fallback: 'Google Maps') ??
      'Google Maps';
  set defaultNavigation(String v) =>
      _storage.writeSetting(_kDefaultNavigation, v);

  String get units =>
      _storage.readSetting<String>(_kUnits, fallback: 'Metric') ?? 'Metric';
  set units(String v) => _storage.writeSetting(_kUnits, v);
}
