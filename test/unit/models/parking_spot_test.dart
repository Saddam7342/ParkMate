import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';

void main() {
  final base = ParkingSpot(
    id: 'p1',
    latitude: 33.7077,
    longitude: 73.0501,
    savedAt: DateTime.utc(2026, 6, 11, 18, 48),
  );

  group('ParkingSpot', () {
    test('defaults to an active session', () {
      expect(base.status, ParkingStatus.active);
      expect(base.isActive, isTrue);
      expect(base.completedAt, isNull);
    });

    test('copyWith can complete a session', () {
      final done = base.copyWith(
        status: ParkingStatus.completed,
        completedAt: DateTime.utc(2026, 6, 11, 19, 30),
      );
      expect(done.isActive, isFalse);
      expect(done.status, ParkingStatus.completed);
      expect(done.completedAt, isNotNull);
      expect(done.id, base.id); // identity preserved
    });

    test('copyWith preserves identity fields and overrides others', () {
      final c = base.copyWith(floor: 'Level 2', slot: 'B-42');
      expect(c.id, base.id);
      expect(c.latitude, base.latitude);
      expect(c.floor, 'Level 2');
      expect(c.slot, 'B-42');
    });

    test('JSON round-trips losslessly with full payload', () {
      final full = base.copyWith(
        placeName: 'Centaurus Mall',
        address: 'F-8, Islamabad',
        floor: 'Level 2',
        slot: 'B-42',
        note: 'near lift',
        expiresAt: DateTime.utc(2026, 6, 11, 20, 48),
        vehicleId: 'v1',
        status: ParkingStatus.completed,
        completedAt: DateTime.utc(2026, 6, 11, 19, 30),
      );
      final restored = ParkingSpot.fromJson(full.toJson());
      expect(restored.toJson(), equals(full.toJson()));
    });

    test('JSON round-trips with null optionals (defaults to active)', () {
      final restored = ParkingSpot.fromJson(base.toJson());
      expect(restored.expiresAt, isNull);
      expect(restored.status, ParkingStatus.active);
      expect(restored.toJson(), equals(base.toJson()));
    });

    test('fromJson coerces numeric types and unknown status', () {
      final spot = ParkingSpot.fromJson({
        'id': 'x',
        'latitude': 33, // int, not double
        'longitude': 73,
        'savedAt': '2026-06-11T18:48:00.000Z',
        'status': 'bogus',
      });
      expect(spot.latitude, 33.0);
      expect(spot.status, ParkingStatus.active); // unknown -> active
    });
  });
}
