import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/core/error/result.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';
import 'package:parkmate/app/modules/vehicles/controllers/vehicles_controller.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockVehicleRepository vehicleRepo;
  late MockParkingRepository parkingRepo;

  const defaultCar = Vehicle(
      id: 'v1', type: VehicleType.car, name: 'Tesla Model 3', plate: 'X',
      isDefault: true);
  const bike =
      Vehicle(id: 'v2', type: VehicleType.bike, name: 'Yamaha MT-15', plate: 'Y');

  setUpAll(registerCommonFallbacks);

  setUp(() {
    vehicleRepo = MockVehicleRepository();
    parkingRepo = MockParkingRepository();
    Get.put<VehicleRepository>(vehicleRepo);
    Get.put<ParkingRepository>(parkingRepo);
    when(() => parkingRepo.history()).thenReturn(const Result.ok([]));
  });

  tearDown(Get.reset);

  VehiclesController build() {
    final c = VehiclesController();
    c.onInit();
    return c;
  }

  test('loads vehicles on init and clears loading', () {
    when(() => vehicleRepo.all())
        .thenReturn(const Result.ok([defaultCar, bike]));
    final c = build();
    expect(c.vehicles.length, 2);
    expect(c.loading.value, isFalse);
    expect(c.isEmpty, isFalse);
    expect(c.error.value, isNull);
  });

  test('isEmpty is true when the repo returns an empty garage', () {
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([]));
    final c = build();
    expect(c.isEmpty, isTrue);
  });

  test('load failure surfaces the error message', () {
    when(() => vehicleRepo.all())
        .thenReturn(const Result.err(StorageException('disk full')));
    final c = build();
    expect(c.error.value, 'disk full');
    expect(c.vehicles, isEmpty);
  });

  test('subtitle summarises count and default vehicle', () {
    when(() => vehicleRepo.all())
        .thenReturn(const Result.ok([defaultCar, bike]));
    final c = build();
    expect(c.subtitle, '2 vehicles · Tesla is your default');
  });

  test('subtitle handles the empty garage', () {
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([]));
    final c = build();
    expect(c.subtitle, 'No vehicles yet');
  });

  test('sessionsFor counts only matching history entries', () {
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([defaultCar]));
    ParkingSpot spot(String veh) => ParkingSpot(
        id: veh, latitude: 0, longitude: 0, savedAt: DateTime.now(),
        vehicleId: veh);
    when(() => parkingRepo.history()).thenReturn(
      Result.ok([spot('v1'), spot('v1'), spot('v2')]),
    );
    final c = build();
    expect(c.sessionsFor('v1'), 2);
    expect(c.sessionsFor('v2'), 1);
    expect(c.sessionsFor('none'), 0);
  });

  test('addVehicle delegates to the repository and reloads', () async {
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([defaultCar]));
    when(() => vehicleRepo.add(
          type: any(named: 'type'),
          name: any(named: 'name'),
          plate: any(named: 'plate'),
        )).thenAnswer((_) async => const Result.ok(bike));

    final c = build();
    await c.addVehicle(VehicleType.bike, 'MT', 'Y');

    verify(() => vehicleRepo.add(
        type: VehicleType.bike, name: 'MT', plate: 'Y')).called(1);
    verify(() => vehicleRepo.all()).called(2); // init + reload
  });
}
