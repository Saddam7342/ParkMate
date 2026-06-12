import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

/// Runtime-permission boundary. Location permission is handled by
/// [LocationService] via geolocator's own flow; this covers the
/// notification permission used by the reminder toggle.
class PermissionService extends GetxService {
  /// Requests notification permission. Returns whether it was granted
  /// (notifications are non-critical, so this never throws).
  Future<bool> requestNotifications() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }
}
