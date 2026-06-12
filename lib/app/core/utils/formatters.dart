import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../../data/models/parking_spot.dart';

/// Date/time/number formatting used across the UI. Centralised so the
/// presentation of repository data is consistent everywhere.

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "just now" · "23 min ago" · "2 hr ago" · "Yesterday" · "Mon" · "Jun 8".
String timeAgo(DateTime dt, {DateTime? now}) {
  now ??= DateTime.now();
  final d = now.difference(dt);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (_sameDay(now, dt)) return '${d.inHours} hr ago';
  if (_sameDay(now.subtract(const Duration(days: 1)), dt)) return 'Yesterday';
  if (d.inDays < 7) return DateFormat('EEE').format(dt);
  return DateFormat('MMM d').format(dt);
}

/// Compact age: "23m" · "2h" · "3d".
String ageShort(DateTime dt, {DateTime? now}) {
  now ??= DateTime.now();
  final d = now.difference(dt);
  if (d.inMinutes < 60) return '${math.max(1, d.inMinutes)}m';
  if (d.inHours < 24) return '${d.inHours}h';
  return '${d.inDays}d';
}

/// Wall-clock time, e.g. "6:48 PM".
String formatClock(DateTime dt) => DateFormat('h:mm a').format(dt);

/// Remaining meter time: "1h 12m" · "12m" · "Expired".
String formatRemaining(Duration remaining) {
  if (remaining.isNegative || remaining == Duration.zero) return 'Expired';
  final m = remaining.inMinutes;
  if (m < 60) return '${m}m';
  return '${m ~/ 60}h ${m % 60}m';
}

/// Seconds → "0:07" style clip length.
String formatClip(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Date bucket header for history grouping.
String dateGroup(DateTime dt, {DateTime? now}) {
  now ??= DateTime.now();
  if (_sameDay(now, dt)) return 'Today';
  if (_sameDay(now.subtract(const Duration(days: 1)), dt)) return 'Yesterday';
  if (now.difference(dt).inDays < 7) return DateFormat('EEEE, MMM d').format(dt);
  return DateFormat('MMM d, yyyy').format(dt);
}

/// Human-readable coordinates when no place name is available.
String coordsLabel(double lat, double lng) =>
    '${lat.toStringAsFixed(4)}°, ${lng.toStringAsFixed(4)}°';

/// Display helpers that present a [ParkingSpot] without geocoding (the
/// app has no reverse-geocode service, so coordinates are the fallback).
extension ParkingSpotDisplay on ParkingSpot {
  String get displayPlace =>
      (placeName != null && placeName!.isNotEmpty) ? placeName! : 'Dropped pin';

  String get displayAddress => (address != null && address!.isNotEmpty)
      ? address!
      : coordsLabel(latitude, longitude);

  /// Single-line location: place + floor/slot, else coordinates.
  String get displayLocation {
    if (placeName != null && placeName!.isNotEmpty) {
      return [
        placeName!,
        if (floor != null && floor!.isNotEmpty) floor!,
        if (slot != null && slot!.isNotEmpty) slot!,
      ].join(' · ');
    }
    return coordsLabel(latitude, longitude);
  }

  /// Secondary detail line for list rows: address or floor/slot, else
  /// coordinates as a last resort.
  String get displayDetail {
    final parts = <String>[
      if (floor != null && floor!.isNotEmpty) floor!,
      if (slot != null && slot!.isNotEmpty) slot!,
    ];
    if (parts.isNotEmpty) return parts.join(' · ');
    if (address != null && address!.isNotEmpty) return address!;
    return coordsLabel(latitude, longitude);
  }

  /// The raw coordinates, for the secondary details section.
  String get coordinates => coordsLabel(latitude, longitude);
}
