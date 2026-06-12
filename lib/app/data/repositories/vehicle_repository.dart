import 'package:uuid/uuid.dart';

import '../../core/error/result.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../services/storage_service.dart';

/// Persistence for garage vehicles over [StorageService].
///
/// On first run it seeds a small starter garage so the app isn't empty;
/// thereafter it reflects whatever the user has saved.
class VehicleRepository {
  VehicleRepository(this._storage);

  final StorageService _storage;
  static const _uuid = Uuid();

  /// All vehicles, default first.
  Result<List<Vehicle>> all() {
    return guardSync(() {
      var vehicles =
          _storage.readVehicles().map(Vehicle.fromJson).toList();
      if (vehicles.isEmpty) {
        vehicles = _seed();
      }
      vehicles.sort((a, b) {
        if (a.isDefault == b.isDefault) return 0;
        return a.isDefault ? -1 : 1;
      });
      return vehicles;
    });
  }

  /// Adds a new vehicle, becoming the default if it's the first.
  Future<Result<Vehicle>> add({
    required VehicleType type,
    required String name,
    required String plate,
  }) {
    return guard(() async {
      final existing = _storage.readVehicles();
      final vehicle = Vehicle(
        id: _uuid.v4(),
        type: type,
        name: name.trim().isEmpty ? type.defaultName : name.trim(),
        plate: plate.trim().isEmpty ? 'Unregistered' : plate.trim(),
        isDefault: existing.isEmpty,
      );
      await _storage.putVehicle(vehicle.id, vehicle.toJson());
      return vehicle;
    });
  }

  Future<Result<void>> delete(String id) {
    return guard(() => _storage.deleteVehicle(id));
  }

  // Seeds and persists a starter garage on first launch.
  List<Vehicle> _seed() {
    final seeded = <Vehicle>[
      Vehicle(
        id: _uuid.v4(),
        type: VehicleType.car,
        name: 'Tesla Model 3',
        plate: 'ISB-742 · Pearl White',
        isDefault: true,
      ),
      Vehicle(
        id: _uuid.v4(),
        type: VehicleType.bike,
        name: 'Yamaha MT-15',
        plate: 'RIB-2210 · Ice Fluo',
      ),
      Vehicle(
        id: _uuid.v4(),
        type: VehicleType.bicycle,
        name: 'Trek FX 2',
        plate: 'No plate · Matte Black',
      ),
    ];
    for (final v in seeded) {
      _storage.putVehicle(v.id, v.toJson());
    }
    return seeded;
  }
}
