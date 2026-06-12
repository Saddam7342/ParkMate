import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/core/error/result.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';
import 'package:parkmate/app/modules/vehicles/controllers/vehicles_controller.dart';
import 'package:parkmate/app/modules/vehicles/views/vehicles_view.dart';

import '../helpers/mocks.dart';
import 'test_harness.dart';

void main() {
  late MockVehicleRepository vehicleRepo;
  late MockParkingRepository parkingRepo;

  setUp(() {
    vehicleRepo = MockVehicleRepository();
    parkingRepo = MockParkingRepository();
    Get.put<VehicleRepository>(vehicleRepo);
    Get.put<ParkingRepository>(parkingRepo);
    when(() => parkingRepo.history()).thenReturn(const Result.ok([]));
  });

  tearDown(Get.reset);

  testWidgets('renders the garage from the repository', (tester) async {
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([
      Vehicle(
          id: 'v1',
          type: VehicleType.car,
          name: 'Tesla Model 3',
          plate: 'ISB-742',
          isDefault: true),
      Vehicle(id: 'v2', type: VehicleType.bike, name: 'Yamaha MT-15', plate: 'Y'),
    ]));
    Get.put(VehiclesController());

    await tester.pumpWidget(testApp(const VehiclesView()));
    await tester.pumpAndSettle();

    expect(find.text('My garage'), findsOneWidget);
    expect(find.text('Tesla Model 3'), findsOneWidget);
    expect(find.text('Yamaha MT-15'), findsOneWidget);
    expect(find.text('DEFAULT'), findsOneWidget);
    expect(find.text('Add a vehicle'), findsOneWidget);
  });

  testWidgets('shows the empty state when the garage is empty',
      (tester) async {
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([]));
    Get.put(VehiclesController());

    await tester.pumpWidget(testApp(const VehiclesView()));
    await tester.pumpAndSettle();

    expect(find.text('Your garage is empty'), findsOneWidget);
  });
}
