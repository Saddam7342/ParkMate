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

  /// The current **active** parking session (most recent un-completed
  /// spot), or null if the vehicle is not currently parked.
  Result<ParkingSpot?> current() {
    return history().map((spots) {
      for (final spot in spots) {
        if (spot.isActive) return spot;
      }
      return null;
    });
  }

  /// Persists [spot] (insert or update).
  Future<Result<ParkingSpot>> save(ParkingSpot spot) {
    return guard(() async {
      await _storage.putParking(spot.id, spot.toJson());
      return spot;
    });
  }

  /// Marks a session completed (the user found the vehicle). The spot
  /// stays in history; it just stops being the active session.
  Future<Result<ParkingSpot>> complete(ParkingSpot spot) {
    return guard(() async {
      final done = spot.copyWith(
        status: ParkingStatus.completed,
        completedAt: DateTime.now(),
      );
      await _storage.putParking(done.id, done.toJson());
      return done;
    });
  }

  /// Deletes a spot by id.
  Future<Result<void>> delete(String id) {
    return guard(() => _storage.deleteParking(id));
  }
}
