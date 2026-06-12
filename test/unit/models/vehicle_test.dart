import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';

void main() {
  group('Vehicle', () {
    const v = Vehicle(
      id: 'v1',
      type: VehicleType.car,
      name: 'Tesla Model 3',
      plate: 'ISB-742',
      isDefault: true,
    );

    test('shortName is the first word of the name', () {
      expect(v.shortName, 'Tesla');
      expect(
        const Vehicle(id: 'x', type: VehicleType.bike, name: 'MT', plate: '')
            .shortName,
        'MT',
      );
    });

    test('copyWith keeps id and overrides selected fields', () {
      final updated = v.copyWith(name: 'Model Y', isDefault: false);
      expect(updated.id, 'v1');
      expect(updated.name, 'Model Y');
      expect(updated.isDefault, isFalse);
      expect(updated.type, VehicleType.car);
    });

    test('JSON round-trips losslessly', () {
      final restored = Vehicle.fromJson(v.toJson());
      expect(restored.toJson(), equals(v.toJson()));
    });

    test('fromJson applies defaults for missing/unknown fields', () {
      final restored = Vehicle.fromJson({'id': 'z', 'type': 'spaceship'});
      expect(restored.type, VehicleType.car); // unknown -> car
      expect(restored.name, 'My Car');
      expect(restored.plate, 'Unregistered');
      expect(restored.isDefault, isFalse);
    });
  });

  group('VehicleType', () {
    test('labels and default names', () {
      expect(VehicleType.car.label, 'Car');
      expect(VehicleType.bike.defaultName, 'My Bike');
      expect(VehicleType.bicycle.label, 'Bicycle');
    });

    test('fromName parses known and falls back on unknown/null', () {
      expect(VehicleType.fromName('bike'), VehicleType.bike);
      expect(VehicleType.fromName('unknown'), VehicleType.car);
      expect(VehicleType.fromName(null), VehicleType.car);
    });
  });
}
