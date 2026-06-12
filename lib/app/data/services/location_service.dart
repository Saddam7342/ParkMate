// Hide geolocator's own PermissionDeniedException — we use our typed one.
import 'package:geolocator/geolocator.dart' hide PermissionDeniedException;
import 'package:get/get.dart';

import '../../core/error/app_exception.dart';

/// GPS + geodesy boundary, backed by geolocator.
///
/// Centralises the **location permission flow** and the device fix,
/// and exposes distance/bearing helpers used by Find Vehicle. Throws
/// typed [AppException]s so callers never see raw plugin errors.
class LocationService extends GetxService {
  /// Ensures location is enabled and permission is granted, throwing a
  /// typed error otherwise. Returns the granted permission.
  Future<LocationPermission> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationDisabledException();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const PermissionDeniedException(
        'Location permission is permanently denied. Enable it in Settings.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw const PermissionDeniedException(
        'Location permission is required to save and find your car.',
      );
    }
    return permission;
  }

  /// The last cached fix, if any — does **not** prompt for permission.
  /// Used for opportunistic distance display without interrupting the user.
  Future<Position?> lastKnown() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }

  /// A one-shot high-accuracy fix.
  Future<Position> current() async {
    await ensurePermission();
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      throw LocationException('Could not get your location.', e);
    }
  }

  /// A continuous stream of fixes (for live distance on Find Vehicle).
  Stream<Position> stream({int distanceFilterMeters = 4}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    );
  }

  /// Great-circle distance in metres between two points.
  double distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);

  /// Initial bearing in degrees (0–360, clockwise from north).
  double bearingDegrees(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final raw = Geolocator.bearingBetween(lat1, lng1, lat2, lng2);
    return (raw % 360 + 360) % 360;
  }
}
