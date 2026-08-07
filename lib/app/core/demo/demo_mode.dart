import 'package:geolocator/geolocator.dart' hide PermissionDeniedException;

import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/data/services/compass_service.dart';
import 'package:parkmate/app/data/services/location_service.dart';
import 'package:parkmate/app/data/services/storage_service.dart';

/// Screenshot / demo mode. Enabled only with `--dart-define=DEMO=true`;
/// the default is `false`, so this whole path is tree-shaken out of a
/// normal release build.
///
/// It seeds a fictional parked spot + history (in Dubai) and swaps in
/// stubbed location/compass services so the real UI renders with a safe,
/// made-up location — never the device's real GPS. Used to capture Play
/// Store screenshots without leaking a real location.
const bool kDemoMode = bool.fromEnvironment('DEMO');

/// When true (default in demo mode) the home screen starts in the parked
/// state; pass `--dart-define=DEMO_PARKED=false` to capture the unparked
/// hero (the "I've Parked" orb) instead.
const bool kDemoParked = bool.fromEnvironment('DEMO_PARKED', defaultValue: true);

// The fictional car location (The Dubai Mall) and a device position a
// short walk away, so distance/bearing read realistically.
const double _carLat = 25.19720;
const double _carLng = 55.27960;
const double _deviceLat = 25.19835;
const double _deviceLng = 55.28028;

/// Seeds demo data into storage. Call once in `main()` before `runApp`.
Future<void> seedDemoData(StorageService storage) async {
  final repo = ParkingRepository(storage);
  SettingsRepository(storage).onboarded = true; // skip onboarding

  for (final s in repo.history().valueOrNull ?? const <ParkingSpot>[]) {
    await repo.delete(s.id);
  }

  final now = DateTime.now();
  final spots = <ParkingSpot>[
    if (kDemoParked)
      ParkingSpot(
        id: 'demo-active',
        latitude: _carLat,
        longitude: _carLng,
        savedAt: now.subtract(const Duration(minutes: 12)),
        placeName: 'The Dubai Mall',
        address: 'Financial Center Rd, Downtown',
        floor: 'Level 3',
        slot: 'Bay P42',
        expiresAt: now.add(const Duration(hours: 1, minutes: 48)),
      ),
    _completed('Mall of the Emirates', 'Sheikh Zayed Rd', 'Level 2', 'Bay C18',
        now.subtract(const Duration(days: 1, hours: 3)), 25.1181, 55.2003),
    _completed('Dubai Marina Walk', 'Marina Promenade', 'P1', 'Bay 07',
        now.subtract(const Duration(days: 2, hours: 6)), 25.0805, 55.1403),
    _completed('Burj Park', 'Sheikh Mohammed bin Rashid Blvd', null, null,
        now.subtract(const Duration(days: 3, hours: 2)), 25.1940, 55.2760),
  ];
  for (final s in spots) {
    await repo.save(s);
  }
}

ParkingSpot _completed(String place, String address, String? floor,
        String? slot, DateTime at, double lat, double lng) =>
    ParkingSpot(
      id: 'demo-$place',
      latitude: lat,
      longitude: lng,
      savedAt: at,
      placeName: place,
      address: address,
      floor: floor,
      slot: slot,
      status: ParkingStatus.completed,
      completedAt: at.add(const Duration(hours: 1)),
    );

/// Location stub: a fixed device fix a short walk from the demo car, so
/// distance shows ~140 m. Never calls the platform GPS or asks permission.
class DemoLocationService extends LocationService {
  static final Position _pos = Position(
    latitude: _deviceLat,
    longitude: _deviceLng,
    timestamp: DateTime.now(),
    accuracy: 6,
    altitude: 12,
    altitudeAccuracy: 3,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<LocationPermission> ensurePermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position?> lastKnown() async => _pos;

  @override
  Future<Position> current() async => _pos;

  @override
  Stream<Position> stream({int distanceFilterMeters = 4}) async* {
    yield _pos;
  }
}

/// Compass stub: holds a fixed heading so the needle sits at a natural
/// angle (roughly pointing toward the demo car).
class DemoCompassService extends CompassService {
  @override
  bool get isAvailable => true;

  @override
  Stream<double>? headingStream() async* {
    yield 205;
  }
}
