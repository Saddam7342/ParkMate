import 'dart:async';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/core/utils/formatters.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';
import 'package:parkmate/app/data/services/compass_service.dart';
import 'package:parkmate/app/data/services/location_service.dart';
import 'package:parkmate/app/data/services/maps_service.dart';

/// Find Vehicle view-model — real wayfinding back to the saved spot.
///
/// * [LocationService] streams the user's position → live distance and
///   the bearing to the vehicle.
/// * [CompassService] streams the device heading (with a graceful
///   fallback when no magnetometer exists).
/// * [MapsService] hands off to an external maps app on request.
class FindVehicleController extends GetxController {
  final ParkingRepository _parking = Get.find();
  final VehicleRepository _vehicles = Get.find();
  final LocationService _location = Get.find();
  final CompassService _compass = Get.find();
  final MapsService _maps = Get.find();

  final String title = 'Find my vehicle';

  final Rxn<ParkingSpot> _spot = Rxn<ParkingSpot>();

  /// Header subtitle (vehicle · place), set once when the spot loads.
  String subtitle = '';

  /// Device heading (degrees, magnetic north).
  final RxDouble headingDeg = 0.0.obs;

  /// Live straight-line distance to the vehicle, in metres.
  final RxInt distanceMeters = 0.obs;

  /// Bearing from the user to the vehicle (degrees from north).
  final RxDouble _targetBearingDeg = 0.0.obs;

  final RxBool _hasFix = false.obs;

  StreamSubscription<double>? _headingSub;
  StreamSubscription<Position>? _positionSub;

  @override
  void onInit() {
    super.onInit();
    _spot.value = _parking.current().valueOrNull;
    _subtitle();
    _startCompass();
    _startLocation();
  }

  @override
  void onClose() {
    _headingSub?.cancel();
    _positionSub?.cancel();
    super.onClose();
  }

  void _subtitle() {
    final spot = _spot.value;
    if (spot == null) {
      subtitle = 'No vehicle saved yet';
      return;
    }
    final vehicles = _vehicles.all().valueOrNull ?? const <Vehicle>[];
    final v = vehicles.firstWhere(
      (e) => e.id == spot.vehicleId,
      orElse: () => vehicles.isEmpty
          ? const Vehicle(
              id: '', type: VehicleType.car, name: 'Your vehicle', plate: '')
          : vehicles.first,
    );
    subtitle = '${v.name} · ${spot.displayPlace}';
  }

  // ─────────────────────────── Compass ───────────────────────────
  void _startCompass() {
    final stream = _compass.headingStream();
    if (stream == null) return; // no magnetometer → needle holds at 0°
    _headingSub = stream.listen((h) => headingDeg.value = h);
  }

  // ─────────────────────────── Location ──────────────────────────
  Future<void> _startLocation() async {
    final spot = _spot.value;
    if (spot == null) return;
    try {
      final first = await _location.current(); // permission + initial fix
      _onPosition(first, spot);
      _positionSub = _location
          .stream()
          .listen((p) => _onPosition(p, spot), onError: (_) {});
    } on AppException catch (e) {
      _snack(e.message);
    }
  }

  void _onPosition(Position p, ParkingSpot spot) {
    _hasFix.value = true;
    distanceMeters.value = _location
        .distanceMeters(p.latitude, p.longitude, spot.latitude, spot.longitude)
        .round();
    _targetBearingDeg.value = _location.bearingDegrees(
        p.latitude, p.longitude, spot.latitude, spot.longitude);
  }

  // ─────────────────────── Derived display ───────────────────────
  /// Bearing of the vehicle relative to where the device is pointing.
  double get relativeBearingDeg {
    final r = (_targetBearingDeg.value - headingDeg.value) % 360;
    return (r + 360) % 360;
  }

  static const List<String> _points = [
    'North', 'North-East', 'East', 'South-East',
    'South', 'South-West', 'West', 'North-West', //
  ];

  String get directionLabel =>
      _points[(relativeBearingDeg / 45).round() % 8];

  int get etaMinutes => math.max(1, (distanceMeters.value / 83).round());

  // Straight-line guidance (no turn-by-turn routing engine integrated).
  String get turnInstruction =>
      _hasFix.value ? 'Head $directionLabel' : 'Locating your vehicle…';

  String get turnDetail => _hasFix.value
      ? '${distanceMeters.value} m · straight-line guidance'
      : 'Waiting for GPS';

  // ───────────────────────── Actions ─────────────────────────────
  void onBack() => Get.back<void>();

  void onStartAr() => _snack('AR navigation is coming soon.');

  void onFound() {
    _snack('Glad you found it!');
    Get.back<void>();
  }

  Future<void> onMapOption(String option) async {
    final spot = _spot.value;
    if (spot == null) return;
    try {
      switch (option) {
        case 'Walking':
          await _maps.openWalkingRoute(spot.latitude, spot.longitude);
        case 'Apple Maps':
          await _maps.openAppleMaps(spot.latitude, spot.longitude);
        default:
          await _maps.openGoogleMaps(spot.latitude, spot.longitude);
      }
    } on AppException catch (e) {
      _snack(e.message);
    }
  }

  void _snack(String message) =>
      Get.snackbar('ParkMate', message, snackPosition: SnackPosition.BOTTOM);
}
