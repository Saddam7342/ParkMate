import 'dart:async';
import 'dart:math' as math;

import 'package:get/get.dart';

/// View-model for the Find Vehicle screen.
///
/// Drives a **simulated live navigation feed** — an organically
/// drifting compass heading and a slowly closing distance — so the
/// screen feels alive without any real sensors or routing. This is
/// presentation simulation, not business logic; swap the timer for a
/// real heading/location stream later and the view is unchanged.
class FindVehicleController extends GetxController {
  // ─────────────────────────── Header ────────────────────────────
  final String title = 'Find my vehicle';
  final String subtitle = 'Tesla Model 3 · Centaurus Mall';

  // ───────────────────── Turn-by-turn (mock) ─────────────────────
  final String turnInstruction = 'Turn right at Atrium exit';
  final String turnDetail = 'then 120 m · escalator to Level 2';

  // ─────────────────────── Live compass state ────────────────────
  /// Device heading in degrees (simulated drift).
  final RxDouble headingDeg = 0.0.obs;

  /// Bearing from the user to the vehicle (north-east in the design).
  static const double targetBearingDeg = 42;

  /// Live distance to the vehicle, in metres.
  final RxInt distanceMeters = 742.obs;

  /// Relative bearing of the vehicle from the current heading (0–360).
  double get relativeBearingDeg {
    final r = (targetBearingDeg - headingDeg.value) % 360;
    return (r + 360) % 360;
  }

  static const List<String> _compassPoints = [
    'North',
    'North-East',
    'East',
    'South-East',
    'South',
    'South-West',
    'West',
    'North-West',
  ];

  /// Eight-point compass label for [relativeBearingDeg].
  String get directionLabel =>
      _compassPoints[(relativeBearingDeg / 45).round() % 8];

  /// Walking ETA in minutes (≈ 83 m/min).
  int get etaMinutes => math.max(1, (distanceMeters.value / 83).round());

  // ──────────────────────── Simulation loop ──────────────────────
  Timer? _timer;
  final math.Random _rnd = math.Random();
  double _elapsed = 0; // seconds
  double _baseDistance = 742;
  int _ticks = 0;

  @override
  void onInit() {
    super.onInit();
    _timer = Timer.periodic(const Duration(milliseconds: 60), _tick);
  }

  void _tick(Timer _) {
    _elapsed += 0.06;
    // Organic heading drift (sum of detuned sines) — mirrors the design.
    headingDeg.value = 8 * math.sin(_elapsed / 2.6) +
        4 * math.sin(_elapsed / 0.9 + 2) +
        2 * math.sin(_elapsed / 0.38);

    _ticks++;
    if (_ticks % 13 == 0) {
      // Roughly every 800 ms: edge closer, with a gentle flutter.
      if (_baseDistance > 6) {
        _baseDistance = math.max(6, _baseDistance - (1 + _rnd.nextDouble() * 3));
      }
      final flutter = math.sin(_elapsed) * 2;
      distanceMeters.value = (_baseDistance + flutter).round();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  // ───────────────────── Interaction stubs (no-op) ───────────────
  void onBack() {}
  void onStartAr() {}
  void onFound() {}
  void onMapOption(String option) {}
}
