import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockStorageService storage;
  late SettingsRepository repo;

  setUp(() {
    storage = MockStorageService();
    repo = SettingsRepository(storage);
    when(() => storage.writeSetting(any(), any())).thenAnswer((_) async {});
  });

  group('defaults when nothing stored', () {
    test('booleans use their documented defaults', () {
      when(() => storage.readSetting<bool>('notif_expiry', fallback: true))
          .thenReturn(null);
      when(() => storage.readSetting<bool>('notif_smart', fallback: true))
          .thenReturn(null);
      when(() => storage.readSetting<bool>('notif_street', fallback: false))
          .thenReturn(null);

      expect(repo.expiryReminders, isTrue);
      expect(repo.smartDetection, isTrue);
      expect(repo.streetCleaning, isFalse);
    });

    test('scalar prefs use their defaults', () {
      when(() => storage.readSetting<int>('pref_reminder_lead', fallback: 15))
          .thenReturn(null);
      when(() => storage.readSetting<String>('pref_default_nav',
          fallback: 'Google Maps')).thenReturn(null);
      when(() => storage.readSetting<String>('pref_units', fallback: 'Metric'))
          .thenReturn(null);

      expect(repo.reminderLeadMinutes, 15);
      expect(repo.defaultNavigation, 'Google Maps');
      expect(repo.units, 'Metric');
    });
  });

  group('reads stored values', () {
    test('returns the persisted value when present', () {
      when(() => storage.readSetting<bool>('notif_expiry', fallback: true))
          .thenReturn(false);
      expect(repo.expiryReminders, isFalse);
    });
  });

  group('writes', () {
    test('setters persist through storage', () {
      repo
        ..expiryReminders = false
        ..reminderLeadMinutes = 30
        ..units = 'Imperial';

      verify(() => storage.writeSetting('notif_expiry', false)).called(1);
      verify(() => storage.writeSetting('pref_reminder_lead', 30)).called(1);
      verify(() => storage.writeSetting('pref_units', 'Imperial')).called(1);
    });
  });
}
