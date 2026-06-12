import '../../core/error/result.dart';
import '../models/parking_spot.dart';
import '../services/storage_service.dart';

/// Persistence for parking spots — the current spot plus the full
/// history — over [StorageService]. All reads/writes return a [Result]
/// so callers handle storage failures explicitly.
class ParkingRepository {
  ParkingRepository(this._storage);

  final StorageService _storage;

  /// All saved spots, newest first.
  Result<List<ParkingSpot>> history() {
    return guardSync(() {
      final spots = _storage
          .readParking()
          .map(ParkingSpot.fromJson)
          .toList()
        ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
      return spots;
    });
  }

  /// The most recent spot, or null if the garage history is empty.
  Result<ParkingSpot?> current() {
    return history().map((spots) => spots.isEmpty ? null : spots.first);
  }

  /// Persists [spot] (insert or update).
  Future<Result<ParkingSpot>> save(ParkingSpot spot) {
    return guard(() async {
      await _storage.putParking(spot.id, spot.toJson());
      return spot;
    });
  }

  /// Deletes a spot by id.
  Future<Result<void>> delete(String id) {
    return guard(() => _storage.deleteParking(id));
  }
}
