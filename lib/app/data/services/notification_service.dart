import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../core/error/app_exception.dart';

/// Routed when the user taps the active-parking notification or one of
/// its actions. Set by the app layer (see `notification_router.dart`) so
/// this service stays free of module/route dependencies.
typedef NotificationActionCallback = void Function(String? actionId);

/// Top-level entry point handed to the plugin. Tapping a notification
/// (body or action) while the app is running routes through here.
@pragma('vm:entry-point')
void notificationResponseHandler(NotificationResponse response) {
  NotificationService.onAction?.call(response.actionId);
}

/// Local notifications boundary, backed by flutter_local_notifications.
///
/// Owns the expiry reminder plus the **ongoing active-parking
/// notification** — a persistent, brand-iconed banner showing where the
/// vehicle is parked, with "Take me to the car" / "I've found it"
/// actions. Failures are non-fatal.
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'parking_reminders';
  static const String _channelName = 'Parking reminders';

  // ── Active-parking (ongoing) ──
  static const int activeParkingId = 7240001;
  static const String _activeChannelId = 'parking_active';
  static const String _activeChannelName = 'Active parking';
  static const String _activeCategory = 'pm_active_parking';
  static const Color _accent = Color(0xFF4F8CFF);

  /// Action ids shared with the app-layer router.
  static const String actionTakeMeBack = 'pm_take_me_back';
  static const String actionFoundIt = 'pm_found_it';

  /// Set by the app layer to handle taps/actions (kept out of this
  /// service to avoid depending on controllers/routes).
  static NotificationActionCallback? onAction;

  /// Action id captured when a cold launch was triggered by tapping the
  /// notification. `null` if the app started normally; `''` for a plain
  /// body tap (no action button).
  String? _pendingLaunchAction;
  String? get pendingLaunchAction => _pendingLaunchAction;
  void clearPendingLaunchAction() => _pendingLaunchAction = null;

  Future<NotificationService> init() async {
    try {
      tz.initializeTimeZones();
      final localName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localName));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      final darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: [
          DarwinNotificationCategory(
            _activeCategory,
            actions: [
              DarwinNotificationAction.plain(
                actionTakeMeBack,
                'Take me to the car',
                options: {DarwinNotificationActionOption.foreground},
              ),
              DarwinNotificationAction.plain(
                actionFoundIt,
                "I've found it",
                options: {DarwinNotificationActionOption.foreground},
              ),
            ],
          ),
        ],
      );
      await _plugin.initialize(
        InitializationSettings(android: android, iOS: darwin),
        onDidReceiveNotificationResponse: notificationResponseHandler,
      );

      // Capture a cold launch that came from tapping the notification.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _pendingLaunchAction = launch!.notificationResponse?.actionId ?? '';
      }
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

  // ───────────────────── Active-parking notification ─────────────────
  /// Shows (or refreshes) the ongoing "your car is parked" notification.
  /// [location] is the single line of body text (place / address).
  Future<void> showActiveParking({required String location}) async {
    try {
      await requestPermission();
      final android = AndroidNotificationDetails(
        _activeChannelId,
        _activeChannelName,
        channelDescription:
            'Shows where your vehicle is parked while a session is active',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        icon: 'ic_stat_beacon',
        color: _accent,
        largeIcon: const DrawableResourceAndroidBitmap('notification_beacon'),
        styleInformation: BigTextStyleInformation(
          location,
          contentTitle: 'Your car is parked',
        ),
        actions: const [
          AndroidNotificationAction(
            actionTakeMeBack,
            'Take me to the car',
            showsUserInterface: true,
          ),
          AndroidNotificationAction(
            actionFoundIt,
            "I've found it",
            showsUserInterface: true,
          ),
        ],
      );
      const darwin = DarwinNotificationDetails(
        categoryIdentifier: _activeCategory,
        presentBanner: false,
        presentList: true,
      );
      await _plugin.show(
        activeParkingId,
        'Your car is parked',
        location,
        NotificationDetails(android: android, iOS: darwin),
      );
    } catch (_) {
      // Non-fatal — the in-app state is the source of truth.
    }
  }

  /// Clears the ongoing active-parking notification.
  Future<void> cancelActiveParking() => _plugin.cancel(activeParkingId);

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
            icon: 'ic_stat_beacon',
            color: _accent,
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
