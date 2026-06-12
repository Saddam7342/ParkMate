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
    test('media flags reflect optional paths', () {
      expect(base.hasPhoto, isFalse);
      expect(base.hasVoiceNote, isFalse);
      final withMedia =
          base.copyWith(photoPath: '/p.jpg', voiceNotePath: '/v.m4a');
      expect(withMedia.hasPhoto, isTrue);
      expect(withMedia.hasVoiceNote, isTrue);
    });

    test('empty media strings are treated as absent (boundary)', () {
      final empty = base.copyWith(photoPath: '', voiceNotePath: '');
      expect(empty.hasPhoto, isFalse);
      expect(empty.hasVoiceNote, isFalse);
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
        photoPath: '/p.jpg',
        voiceNotePath: '/v.m4a',
        voiceDurationSeconds: 7,
        expiresAt: DateTime.utc(2026, 6, 11, 20, 48),
        vehicleId: 'v1',
      );
      final restored = ParkingSpot.fromJson(full.toJson());
      expect(restored.toJson(), equals(full.toJson()));
    });

    test('JSON round-trips with null optionals', () {
      final restored = ParkingSpot.fromJson(base.toJson());
      expect(restored.expiresAt, isNull);
      expect(restored.voiceDurationSeconds, 0);
      expect(restored.toJson(), equals(base.toJson()));
    });

    test('fromJson coerces numeric types (int lat/lng)', () {
      final spot = ParkingSpot.fromJson({
        'id': 'x',
        'latitude': 33, // int, not double
        'longitude': 73,
        'savedAt': '2026-06-11T18:48:00.000Z',
      });
      expect(spot.latitude, 33.0);
      expect(spot.longitude, 73.0);
    });
  });
}
