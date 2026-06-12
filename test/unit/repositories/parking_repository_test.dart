import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockStorageService storage;
  late ParkingRepository repo;

  setUp(() {
    storage = MockStorageService();
    repo = ParkingRepository(storage);
  });

  Map<String, dynamic> spotJson(String id, DateTime savedAt) => ParkingSpot(
        id: id,
        latitude: 1,
        longitude: 2,
        savedAt: savedAt,
        vehicleId: 'v1',
      ).toJson();

  group('history', () {
    test('returns spots sorted newest-first', () {
      when(storage.readParking).thenReturn([
        spotJson('old', DateTime.utc(2026, 1, 15)),
        spotJson('new', DateTime.utc(2026, 6, 15)),
        spotJson('mid', DateTime.utc(2026, 3, 15)),
      ]);
      final result = repo.history();
      final ids = result.valueOrNull!.map((s) => s.id).toList();
      expect(ids, ['new', 'mid', 'old']);
    });

    test('returns empty list when storage is empty', () {
      when(storage.readParking).thenReturn([]);
      expect(repo.history().valueOrNull, isEmpty);
    });

    test('wraps storage failure in Err(StorageException)', () {
      when(storage.readParking).thenThrow(const StorageException('disk'));
      expect(repo.history().errorOrNull, isA<StorageException>());
    });
  });

  group('current', () {
    test('returns the newest spot', () {
      when(storage.readParking).thenReturn([
        spotJson('old', DateTime.utc(2026, 1, 15)),
        spotJson('new', DateTime.utc(2026, 6, 15)),
      ]);
      expect(repo.current().valueOrNull!.id, 'new');
    });

    test('returns null when there is no history', () {
      when(storage.readParking).thenReturn([]);
      expect(repo.current().valueOrNull, isNull);
    });

    test('ignores completed sessions (active vs completed state)', () {
      final completed = ParkingSpot(
        id: 'done',
        latitude: 1,
        longitude: 2,
        savedAt: DateTime.utc(2026, 6, 15),
        status: ParkingStatus.completed,
      ).toJson();
      when(storage.readParking).thenReturn([
        completed,
        spotJson('older-active', DateTime.utc(2026, 3, 15)),
      ]);
      // Newest is completed → current() returns the older active one.
      expect(repo.current().valueOrNull!.id, 'older-active');
    });

    test('returns null when all sessions are completed', () {
      final completed = ParkingSpot(
        id: 'done',
        latitude: 1,
        longitude: 2,
        savedAt: DateTime.utc(2026, 6, 15),
        status: ParkingStatus.completed,
      ).toJson();
      when(storage.readParking).thenReturn([completed]);
      expect(repo.current().valueOrNull, isNull);
    });
  });

  group('complete', () {
    test('marks the session completed and persists it', () async {
      when(() => storage.putParking(any(), any())).thenAnswer((_) async {});
      final spot = ParkingSpot(
        id: 'p1', latitude: 1, longitude: 2, savedAt: DateTime.utc(2026, 6, 15));
      final result = await repo.complete(spot);
      expect(result.valueOrNull!.status, ParkingStatus.completed);
      expect(result.valueOrNull!.completedAt, isNotNull);
      verify(() => storage.putParking('p1', any())).called(1);
    });
  });

  group('save', () {
    test('persists the spot and returns it', () async {
      when(() => storage.putParking(any(), any())).thenAnswer((_) async {});
      final spot = ParkingSpot(
        id: 'p1',
        latitude: 1,
        longitude: 2,
        savedAt: DateTime.utc(2026, 6, 15),
      );
      final result = await repo.save(spot);
      expect(result.valueOrNull, spot);
      verify(() => storage.putParking('p1', spot.toJson())).called(1);
    });

    test('returns Err when storage write fails', () async {
      when(() => storage.putParking(any(), any()))
          .thenThrow(const StorageException('full'));
      final result = await repo.save(
        ParkingSpot(id: 'p', latitude: 0, longitude: 0, savedAt: DateTime.now()),
      );
      expect(result.errorOrNull, isA<StorageException>());
    });
  });

  group('delete', () {
    test('removes the spot by id', () async {
      when(() => storage.deleteParking(any())).thenAnswer((_) async {});
      final result = await repo.delete('p1');
      expect(result.isOk, isTrue);
      verify(() => storage.deleteParking('p1')).called(1);
    });
  });
}
