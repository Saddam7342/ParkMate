import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

/// Reverse-geocoding boundary, backed by the OS geocoder (no API key).
///
/// Turns coordinates into a friendly place name + street address.
/// Best-effort: on failure/timeout it returns null and callers fall
/// back to coordinates, so saving a spot is never blocked.
class GeocodingService extends GetxService {
  Future<({String? placeName, String? address})?> lookup(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude)
          .timeout(const Duration(seconds: 6));
      if (placemarks.isEmpty) return null;

      final p = placemarks.first;
      final placeName = _firstMeaningful([p.name, p.subLocality, p.locality]) ??
          p.administrativeArea;

      final addressParts = <String?>[
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
      ]
          .where((s) => s != null && s.trim().isNotEmpty && s != placeName)
          .map((s) => s!.trim())
          .toSet()
          .toList();

      return (
        placeName: placeName,
        address: addressParts.isEmpty ? null : addressParts.join(', '),
      );
    } catch (_) {
      return null;
    }
  }

  /// First non-empty, non-numeric candidate (skips raw house numbers).
  String? _firstMeaningful(List<String?> candidates) {
    for (final c in candidates) {
      final v = c?.trim();
      if (v == null || v.isEmpty) continue;
      if (RegExp(r'^[0-9\s-]+$').hasMatch(v)) continue;
      return v;
    }
    return null;
  }
}
