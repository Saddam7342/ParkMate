import 'package:get/get.dart';

import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/data/services/permission_service.dart';

/// View-model for the Profile screen.
///
/// Notification toggles and parking preferences are persisted through
/// [SettingsRepository]; enabling reminders requests OS notification
/// permission. The "spots saved" count is read live from the parking
/// history.
class ProfileController extends GetxController {
  final SettingsRepository _settings = Get.find();
  final ParkingRepository _parking = Get.find();
  final PermissionService _permissions = Get.find();

  // ─────────────────────────── Identity ──────────────────────────
  final String name = 'Saddam';
  final String email = 'saddamhh21@gmail.com';
  final String initial = 'S';

  String get spotsSaved {
    final count = _parking.history().valueOrNull?.length ?? 0;
    return '$count spots saved';
  }

  // ───────────────────────── Subscription ────────────────────────
  final String proTag = 'PARKMATE PRO';
  final String proTitle = 'Park smarter, worry less';
  final String proBody =
      'AR navigation, unlimited photo history and smart expiry alerts.';
  final String proCta = 'Try free for 14 days';

  // ─────────────────── Persisted reactive settings ───────────────
  late final RxBool expiryReminders;
  late final RxBool smartDetection;
  late final RxBool streetCleaning;
  late final RxInt reminderLeadMinutes;
  late final RxString defaultNavigation;
  late final RxString units;

  static const List<int> _leadOptions = [10, 15, 30];

  @override
  void onInit() {
    super.onInit();
    expiryReminders = _settings.expiryReminders.obs;
    smartDetection = _settings.smartDetection.obs;
    streetCleaning = _settings.streetCleaning.obs;
    reminderLeadMinutes = _settings.reminderLeadMinutes.obs;
    defaultNavigation = _settings.defaultNavigation.obs;
    units = _settings.units.obs;
  }

  // ───────────────────────── Toggle setters ──────────────────────
  Future<void> setExpiryReminders(bool value) async {
    expiryReminders.value = value;
    _settings.expiryReminders = value;
    if (value) await _permissions.requestNotifications();
  }

  void setSmartDetection(bool value) {
    smartDetection.value = value;
    _settings.smartDetection = value;
  }

  void setStreetCleaning(bool value) {
    streetCleaning.value = value;
    _settings.streetCleaning = value;
  }

  // ──────────────────────── Preference taps ──────────────────────
  String get reminderLeadLabel => '${reminderLeadMinutes.value} min';

  void onReminderLeadTime() {
    final next =
        _leadOptions[(_leadOptions.indexOf(reminderLeadMinutes.value) + 1) %
            _leadOptions.length];
    reminderLeadMinutes.value = next;
    _settings.reminderLeadMinutes = next;
  }

  void onUnits() {
    final next = units.value == 'Metric' ? 'Imperial' : 'Metric';
    units.value = next;
    _settings.units = next;
  }

  void onDefaultNavigation() {
    final next =
        defaultNavigation.value == 'Google Maps' ? 'Apple Maps' : 'Google Maps';
    defaultNavigation.value = next;
    _settings.defaultNavigation = next;
  }

  // ──────────────────────────── About ────────────────────────────
  final String appVersion = '2.4.1 (latest)';
  final String footerLine =
      'Made with care for people who forget where they parked.';

  void onTryPro() {}
  void onVersion() {}
  void onPrivacy() {}
  void onSendFeedback() {}
}
