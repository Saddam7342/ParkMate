import 'package:flutter_compass/flutter_compass.dart';
import 'package:get/get.dart';

/// Magnetometer heading boundary, backed by flutter_compass.
///
/// Exposes the device heading in degrees (0–360, clockwise from
/// magnetic north). Returns null on devices without a compass sensor,
/// so callers can fall back gracefully.
class CompassService extends GetxService {
  /// Whether this device exposes a compass stream at all.
  bool get isAvailable => FlutterCompass.events != null;

  /// Heading in degrees, or null events on unsupported hardware.
  Stream<double>? headingStream() {
    return FlutterCompass.events?.map((event) {
      final heading = event.heading ?? 0;
      return (heading % 360 + 360) % 360;
    });
  }
}
