import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../core/error/app_exception.dart';

/// Local notifications boundary, backed by flutter_local_notifications.
///
/// Initialises the plugin + the device timezone database, and schedules
/// the parking-expiry reminder. Notification failures are non-fatal —
/// they surface as [NotificationException] only where the caller cares.
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'parking_reminders';
  static const String _channelName = 'Parking reminders';

  Future<NotificationService> init() async {
    try {
      tz.initializeTimeZones();
      final localName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localName));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: darwin),
      );
      return this;
    } catch (e) {
      // Don't block app start if notifications fail to initialise.
      return this;
    }
  }

  /// Requests notification permission on iOS / Android 13+.
  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Schedules an expiry reminder [leadMinutes] before [expiresAt].
  /// Times already in the past are skipped silently.
  Future<void> scheduleExpiryReminder({
    required int id,
    required DateTime expiresAt,
    required int leadMinutes,
    String? placeName,
  }) async {
    final fireAt = expiresAt.subtract(Duration(minutes: leadMinutes));
    if (fireAt.isBefore(DateTime.now())) return;

    try {
      await _plugin.zonedSchedule(
        id,
        'Parking expires soon',
        placeName == null
            ? 'Your parking runs out in $leadMinutes minutes.'
            : 'Parking at $placeName runs out in $leadMinutes minutes.',
        tz.TZDateTime.from(fireAt, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: 'Reminders before your parking meter runs out',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      throw NotificationException('Could not schedule the reminder.', e);
    }
  }

  Future<void> cancel(int id) => _plugin.cancel(id);

  Future<void> cancelAll() => _plugin.cancelAll();
}
