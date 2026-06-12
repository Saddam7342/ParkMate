import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/core/utils/formatters.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';
import 'package:parkmate/app/data/services/geocoding_service.dart';
import 'package:parkmate/app/data/services/haptic_service.dart';
import 'package:parkmate/app/data/services/location_service.dart';
import 'package:parkmate/app/data/services/notification_service.dart';
import 'package:parkmate/app/modules/shell/controllers/shell_controller.dart';
import 'package:parkmate/app/routes/app_pages.dart';

/// Home screen view-model — now backed by real repositories/services.
///
/// Owns the "save parking" workflow: capture a GPS fix → build a
/// [ParkingSpot] → persist via [ParkingRepository] → schedule an expiry
/// reminder → navigate to the Saved screen. Live state (current spot,
/// recent list, distance, meter countdown) is read from the repository.
class HomeController extends GetxController {
  final ParkingRepository _parking = Get.find();
  final VehicleRepository _vehicles = Get.find();
  final LocationService _location = Get.find();
  final GeocodingService _geocoding = Get.find();
  final NotificationService _notifications = Get.find();
  final SettingsRepository _settings = Get.find();
  final HapticService _haptic = Get.find();

  static const _uuid = Uuid();

  /// Default meter window applied when a spot is saved (no UI yet to set
  /// a custom duration — see "hardcoded values" notes).
  static const Duration _defaultMeter = Duration(hours: 2);

  // ─────────────────────────── Greeting ──────────────────────────
  // NOTE: user identity has no backing auth/profile service — these are
  // placeholders (see hardcoded-values report).
  final String greetingName = 'Saddam';
  final String userInitial = 'S';
  late final String greetingWord;
  late final String greetingDate;

  // ───────────────── Weather (no provider integrated) ─────────────
  // NOTE: no weather API — these remain static placeholders.
  final String temperature = '24°';
  final String weatherSummary = 'Clear night · Islamabad';

  // ────────────────────────── Orb copy ───────────────────────────
  final String orbLabel = "I've Parked";
  final String orbHint = 'Location saved in one tap';

  // ─────────────────────── Reactive live state ───────────────────
  final Rxn<ParkingSpot> currentSpot = Rxn<ParkingSpot>();
  final Rxn<Vehicle> spotVehicle = Rxn<Vehicle>();
  final RxList<ParkingSpot> recentSpots = <ParkingSpot>[].obs;
  final RxnInt distanceMetersRx = RxnInt();
  final RxBool saving = false.obs;

  /// Bumped on a timer so time-relative getters re-evaluate under Obx.
  final RxInt tick = 0.obs;
  Timer? _ticker;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    greetingWord = _greetingFor(now.hour);
    greetingDate = DateFormat('EEEE, MMMM d').format(now);
    _load();
    _refreshDistance();
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) => tick.value++);

    // Refresh whenever the Home tab is re-selected (e.g. after a session
    // is completed on Find, or a vehicle is added in Garage).
    if (Get.isRegistered<ShellController>()) {
      ever<int>(Get.find<ShellController>().currentIndex, (index) {
        if (index == ShellController.home) reload();
      });
    }
  }

  /// Re-reads the active spot, recent list and distance.
  void reload() {
    _load();
    _refreshDistance();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    super.onClose();
  }

  String _greetingFor(int h) {
    if (h < 5) return 'Good Night';
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ─────────────────────────── Loading ───────────────────────────
  void _load() {
    final vehicles = _vehicles.all().valueOrNull ?? const [];
    currentSpot.value = _parking.current().valueOrNull;
    spotVehicle.value = _vehicleFor(currentSpot.value, vehicles);
    _loadRecent();
  }

  void _loadRecent() {
    final all = _parking.history().valueOrNull ?? const [];
    recentSpots.assignAll(all.take(3));
  }

  Vehicle? _vehicleFor(ParkingSpot? spot, List<Vehicle> vehicles) {
    if (vehicles.isEmpty) return null;
    final id = spot?.vehicleId;
    return vehicles.firstWhere(
      (v) => v.id == id,
      orElse: () => vehicles.firstWhere(
        (v) => v.isDefault,
        orElse: () => vehicles.first,
      ),
    );
  }

  Future<void> _refreshDistance() async {
    final spot = currentSpot.value;
    if (spot == null) {
      distanceMetersRx.value = null;
      return;
    }
    final pos = await _location.lastKnown();
    if (pos == null) {
      distanceMetersRx.value = null;
      return;
    }
    distanceMetersRx.value = _location
        .distanceMeters(pos.latitude, pos.longitude, spot.latitude, spot.longitude)
        .round();
  }

  // ───────────────────── Vehicle status (display) ────────────────
  bool get hasParked => currentSpot.value != null;

  String get vehicleStatus => hasParked ? 'Parked · Safe' : 'Not parked';

  String get vehicleName => spotVehicle.value?.name ?? 'Your vehicle';

  String get vehicleLocation {
    final spot = currentSpot.value;
    return spot == null
        ? "Tap “I've Parked” to save your spot"
        : spot.displayLocation;
  }

  String get savedAgo {
    tick.value; // re-evaluate under Obx
    final spot = currentSpot.value;
    return spot == null ? '—' : timeAgo(spot.savedAt);
  }

  // ──────────────────────── Distance widget ──────────────────────
  num get distanceMeters => distanceMetersRx.value ?? 0;

  String get distanceCaption {
    if (!hasParked) return 'No vehicle parked';
    final m = distanceMetersRx.value;
    if (m == null) return 'Tap to locate';
    final mins = (m / 83).ceil().clamp(1, 999);
    return '≈ $mins min walk';
  }

  // ───────────────────────── Timer widget ────────────────────────
  Duration? get _remaining {
    final spot = currentSpot.value;
    if (spot?.expiresAt == null) return null;
    return spot!.expiresAt!.difference(DateTime.now());
  }

  double get timerProgress {
    tick.value;
    final spot = currentSpot.value;
    if (spot?.expiresAt == null) return 0;
    final total = spot!.expiresAt!.difference(spot.savedAt).inSeconds;
    if (total <= 0) return 0;
    final left = spot.expiresAt!.difference(DateTime.now()).inSeconds;
    return (left / total).clamp(0.0, 1.0);
  }

  String get timerLabel {
    tick.value;
    final r = _remaining;
    return r == null ? '—' : formatRemaining(r);
  }

  String get timerCaption {
    final r = _remaining;
    if (r == null) return 'No timer';
    return r.isNegative ? 'Meter' : 'Expires in';
  }

  // ───────────────────────── Recent list ─────────────────────────
  List<RecentParking> get recent => recentSpots
      .map((s) => RecentParking(
            place: s.displayPlace,
            detail: s.displayDetail,
            when: timeAgo(s.savedAt),
          ))
      .toList();

  // ───────────────────────── Save workflow ───────────────────────
  Future<void> onParkPressed() async {
    if (saving.value) return;
    saving.value = true;
    _haptic.success();
    try {
      final pos = await _location.current(); // permission flow + fix
      final now = DateTime.now();
      final vehicles = _vehicles.all().valueOrNull ?? const [];
      final defaultVehicle = vehicles.isEmpty
          ? null
          : vehicles.firstWhere((v) => v.isDefault, orElse: () => vehicles.first);

      // Best-effort reverse geocode so the spot reads as a place name.
      final place = await _geocoding.lookup(pos.latitude, pos.longitude);

      final spot = ParkingSpot(
        id: _uuid.v4(),
        latitude: pos.latitude,
        longitude: pos.longitude,
        savedAt: now,
        expiresAt: now.add(_defaultMeter),
        vehicleId: defaultVehicle?.id,
        placeName: place?.placeName,
        address: place?.address,
      );

      final result = await _parking.save(spot);
      await result.when(
        ok: (saved) async {
          currentSpot.value = saved;
          spotVehicle.value = defaultVehicle;
          _loadRecent();
          await _refreshDistance();
          await _scheduleReminder(saved);
          await Get.toNamed<void>(AppRoutes.parkingSaved);
          _load(); // refresh on return
        },
        err: (e) async => _snack(e.message),
      );
    } on AppException catch (e) {
      _snack(e.message);
    } finally {
      saving.value = false;
    }
  }

  Future<void> _scheduleReminder(ParkingSpot spot) async {
    if (!_settings.expiryReminders || spot.expiresAt == null) return;
    try {
      await _notifications.scheduleExpiryReminder(
        id: spot.savedAt.microsecondsSinceEpoch.remainder(1 << 31),
        expiresAt: spot.expiresAt!,
        leadMinutes: _settings.reminderLeadMinutes,
        placeName: spot.placeName,
      );
    } on AppException {
      // Reminder scheduling is non-fatal.
    }
  }

  // ───────────────────────── Navigation ──────────────────────────
  void _goTab(int index) {
    if (Get.isRegistered<ShellController>()) {
      Get.find<ShellController>().changeTab(index);
    }
  }

  void onAvatarPressed() => _goTab(ShellController.profile);

  void onFindPressed() => _goTab(ShellController.find);

  void onVehicleCardPressed() {
    if (hasParked) Get.toNamed<void>(AppRoutes.parkingSaved);
  }

  void onSeeAllRecent() => _goTab(ShellController.history);

  void onRecentPressed(RecentParking item) => _goTab(ShellController.history);

  void _snack(String message) =>
      Get.snackbar('ParkMate', message, snackPosition: SnackPosition.BOTTOM);
}

/// Lightweight display DTO for a recent-parking row.
class RecentParking {
  const RecentParking({
    required this.place,
    required this.detail,
    required this.when,
  });

  final String place;
  final String detail;
  final String when;
}
