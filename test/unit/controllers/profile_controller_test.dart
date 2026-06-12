import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/core/error/result.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/data/services/permission_service.dart';
import 'package:parkmate/app/modules/profile/controllers/profile_controller.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockSettingsRepository settings;
  late MockParkingRepository parking;
  late FakePermissionService permissions;

  setUp(() {
    settings = MockSettingsRepository();
    parking = MockParkingRepository();
    permissions = FakePermissionService();
    Get.put<SettingsRepository>(settings);
    Get.put<ParkingRepository>(parking);
    Get.put<PermissionService>(permissions);

    // Default stored settings.
    when(() => settings.expiryReminders).thenReturn(true);
    when(() => settings.smartDetection).thenReturn(true);
    when(() => settings.streetCleaning).thenReturn(false);
    when(() => settings.reminderLeadMinutes).thenReturn(15);
    when(() => settings.defaultNavigation).thenReturn('Google Maps');
    when(() => settings.units).thenReturn('Metric');
    when(() => parking.history()).thenReturn(const Result.ok([]));
  });

  tearDown(Get.reset);

  ProfileController build() {
    final c = ProfileController();
    c.onInit();
    return c;
  }

  test('seeds reactive state from stored settings', () {
    final c = build();
    expect(c.expiryReminders.value, isTrue);
    expect(c.streetCleaning.value, isFalse);
    expect(c.reminderLeadMinutes.value, 15);
    expect(c.units.value, 'Metric');
  });

  test('spotsSaved reflects the live history count', () {
    when(() => parking.history()).thenReturn(
      Result.ok([
        ParkingSpot(id: 'a', latitude: 0, longitude: 0, savedAt: DateTime.now()),
        ParkingSpot(id: 'b', latitude: 0, longitude: 0, savedAt: DateTime.now()),
      ]),
    );
    expect(build().spotsSaved, '2 spots saved');
  });

  test('enabling expiry reminders persists and requests permission', () async {
    final c = build();
    await c.setExpiryReminders(true);
    verify(() => settings.expiryReminders = true).called(1);
    expect(permissions.notificationRequests, 1);
  });

  test('disabling expiry reminders does NOT request permission', () async {
    final c = build();
    await c.setExpiryReminders(false);
    verify(() => settings.expiryReminders = false).called(1);
    expect(permissions.notificationRequests, 0);
  });

  test('reminder lead time cycles through the options', () {
    final c = build();
    c.onReminderLeadTime(); // 15 -> 30
    expect(c.reminderLeadMinutes.value, 30);
    expect(c.reminderLeadLabel, '30 min');
    c.onReminderLeadTime(); // 30 -> 10
    expect(c.reminderLeadMinutes.value, 10);
    verify(() => settings.reminderLeadMinutes = 30).called(1);
    verify(() => settings.reminderLeadMinutes = 10).called(1);
  });

  test('units and navigation toggle and persist', () {
    final c = build();
    c.onUnits();
    expect(c.units.value, 'Imperial');
    verify(() => settings.units = 'Imperial').called(1);

    c.onDefaultNavigation();
    expect(c.defaultNavigation.value, 'Apple Maps');
    verify(() => settings.defaultNavigation = 'Apple Maps').called(1);
  });
}
