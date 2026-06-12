import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockStorageService storage;
  late VehicleRepository repo;

  setUpAll(registerCommonFallbacks);

  setUp(() {
    storage = MockStorageService();
    repo = VehicleRepository(storage);
  });

  group('all', () {
    test('seeds a starter garage on first run and persists it', () {
      when(storage.readVehicles).thenReturn([]);
      when(() => storage.putVehicle(any(), any())).thenAnswer((_) async {});

      final vehicles = repo.all().valueOrNull!;
      expect(vehicles.length, 3);
      expect(vehicles.first.isDefault, isTrue); // default sorted first
      verify(() => storage.putVehicle(any(), any())).called(3);
    });

    test('returns stored vehicles with the default first', () {
      const def = Vehicle(
          id: 'b', type: VehicleType.car, name: 'B', plate: '', isDefault: true);
      const other =
          Vehicle(id: 'a', type: VehicleType.bike, name: 'A', plate: '');
      when(storage.readVehicles)
          .thenReturn([other.toJson(), def.toJson()]);

      final vehicles = repo.all().valueOrNull!;
      expect(vehicles.first.id, 'b');
      expect(vehicles.last.id, 'a');
    });

    test('wraps storage failure in Err', () {
      when(storage.readVehicles).thenThrow(const StorageException('x'));
      expect(repo.all().errorOrNull, isA<StorageException>());
    });
  });

  group('add', () {
    test('first vehicle becomes the default', () async {
      when(storage.readVehicles).thenReturn([]);
      when(() => storage.putVehicle(any(), any())).thenAnswer((_) async {});

      final result =
          await repo.add(type: VehicleType.bike, name: 'MT', plate: 'X');
      expect(result.valueOrNull!.isDefault, isTrue);
    });

    test('later vehicles are not default', () async {
      when(storage.readVehicles).thenReturn([
        const Vehicle(id: 'a', type: VehicleType.car, name: 'A', plate: '')
            .toJson(),
      ]);
      when(() => storage.putVehicle(any(), any())).thenAnswer((_) async {});

      final result =
          await repo.add(type: VehicleType.bike, name: 'MT', plate: 'X');
      expect(result.valueOrNull!.isDefault, isFalse);
    });

    test('empty name/plate fall back to defaults', () async {
      when(storage.readVehicles).thenReturn([
        const Vehicle(id: 'a', type: VehicleType.car, name: 'A', plate: '')
            .toJson(),
      ]);
      when(() => storage.putVehicle(any(), any())).thenAnswer((_) async {});

      final v = (await repo.add(type: VehicleType.car, name: '  ', plate: ''))
          .valueOrNull!;
      expect(v.name, 'My Car');
      expect(v.plate, 'Unregistered');
    });
  });

  group('delete', () {
    test('removes by id', () async {
      when(() => storage.deleteVehicle(any())).thenAnswer((_) async {});
      expect((await repo.delete('v1')).isOk, isTrue);
      verify(() => storage.deleteVehicle('v1')).called(1);
    });
  });
}
