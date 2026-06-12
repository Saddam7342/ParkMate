import 'package:get/get.dart';

import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';

export 'package:parkmate/app/data/models/vehicle.dart';
export 'package:parkmate/app/data/models/vehicle_type.dart';

/// A read-only emergency-info row.
typedef EmergencyItem = ({String label, String value});

/// View-model for the Vehicles ("My garage") screen.
///
/// Backed by [VehicleRepository] (persistent garage) and
/// [ParkingRepository] (to count real sessions per vehicle).
class VehiclesController extends GetxController {
  final VehicleRepository _vehicleRepo = Get.find();
  final ParkingRepository _parkingRepo = Get.find();

  final String title = 'My garage';

  final RxList<Vehicle> vehicles = <Vehicle>[].obs;
  final RxBool loading = true.obs;
  final RxnString error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void load() {
    loading.value = true;
    _vehicleRepo.all().when(
      ok: (list) {
        vehicles.assignAll(list);
        error.value = null;
      },
      err: (e) => error.value = e.message,
    );
    loading.value = false;
  }

  /// Real session count for a vehicle, from the parking history.
  int sessionsFor(String vehicleId) {
    final history = _parkingRepo.history().valueOrNull ?? const [];
    return history.where((s) => s.vehicleId == vehicleId).length;
  }

  String get subtitle {
    if (vehicles.isEmpty) return 'No vehicles yet';
    final def = vehicles.firstWhere(
      (v) => v.isDefault,
      orElse: () => vehicles.first,
    );
    final plural = vehicles.length == 1 ? 'vehicle' : 'vehicles';
    return '${vehicles.length} $plural · ${def.shortName} is your default';
  }

  bool get isEmpty => !loading.value && vehicles.isEmpty;

  Future<void> addVehicle(VehicleType type, String name, String plate) async {
    final result = await _vehicleRepo.add(type: type, name: name, plate: plate);
    result.when(
      ok: (_) => load(),
      err: (e) => _notify(e.message),
    );
  }

  Future<void> removeVehicle(Vehicle vehicle) async {
    final result = await _vehicleRepo.delete(vehicle.id);
    result.when(
      ok: (_) => load(),
      err: (e) => _notify(e.message),
    );
  }

  void onVehicleOptions(Vehicle vehicle) {}

  void _notify(String message) =>
      Get.snackbar('Garage', message, snackPosition: SnackPosition.BOTTOM);

  // ───────────────────────── Emergency info ──────────────────────
  /// Derived from the default vehicle. Insurance/expiry/contact have no
  /// data model yet, so they read "Not set" rather than showing fakes.
  List<EmergencyItem> get emergencyItems {
    final v = vehicles.isEmpty
        ? null
        : vehicles.firstWhere((e) => e.isDefault, orElse: () => vehicles.first);
    return [
      (
        label: 'Registration',
        value: v == null ? 'No vehicle' : '${v.plate} · ${v.name}',
      ),
      (label: 'Insurance', value: 'Not set'),
      (label: 'Expiry', value: 'Not set'),
      (label: 'Emergency contact', value: 'Not set'),
    ];
  }
}
