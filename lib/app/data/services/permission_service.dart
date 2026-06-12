import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/error/app_exception.dart';

/// Unified runtime-permission boundary for camera, microphone and
/// notifications, backed by permission_handler. (Location permission is
/// handled by [LocationService] via geolocator's own flow.)
class PermissionService extends GetxService {
  Future<void> ensureCamera() => _ensure(Permission.camera, 'Camera');

  Future<void> ensureMicrophone() =>
      _ensure(Permission.microphone, 'Microphone');

  /// Requests notification permission. Returns whether it was granted
  /// (notifications are non-critical, so this never throws).
  Future<bool> requestNotifications() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> _ensure(Permission permission, String label) async {
    final status = await permission.request();
    if (status.isGranted || status.isLimited) return;
    if (status.isPermanentlyDenied) {
      throw PermissionDeniedException(
        '$label access is permanently denied. Enable it in Settings.',
      );
    }
    throw PermissionDeniedException('$label permission is required.');
  }
}
