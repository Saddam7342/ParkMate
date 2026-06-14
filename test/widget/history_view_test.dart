import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/core/error/result.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';
import 'package:parkmate/app/modules/history/controllers/history_controller.dart';
import 'package:parkmate/app/modules/history/views/history_view.dart';

import '../helpers/mocks.dart';
import 'test_harness.dart';

void main() {
  late MockParkingRepository parkingRepo;
  late MockVehicleRepository vehicleRepo;

  const car = Vehicle(
      id: 'c', type: VehicleType.car, name: 'Tesla', plate: '', isDefault: true);
  const bike = Vehicle(id: 'b', type: VehicleType.bike, name: 'MT-15', plate: '');

  ParkingSpot spot(String id, String place, String vehicleId, DateTime at) =>
      ParkingSpot(
        id: id,
        latitude: 33.7,
        longitude: 73.0,
        savedAt: at,
        placeName: place,
        vehicleId: vehicleId,
      );

  setUp(() {
    parkingRepo = MockParkingRepository();
    vehicleRepo = MockVehicleRepository();
    Get.put<ParkingRepository>(parkingRepo);
    Get.put<VehicleRepository>(vehicleRepo);

    final now = DateTime.now();
    when(() => vehicleRepo.all()).thenReturn(const Result.ok([car, bike]));
    when(() => parkingRepo.history()).thenReturn(Result.ok([
      spot('s1', 'Centaurus Mall', 'c', now),
      spot('s2', 'Safa Gold Mall', 'b', now.subtract(const Duration(days: 10))),
    ]));
    Get.put(HistoryController());
  });

  tearDown(Get.reset);

  testWidgets('renders header, search, filters and real sessions',
      (tester) async {
    await tester.pumpWidget(testApp(const HistoryView()));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('Safa Gold Mall'), findsOneWidget);
  });

  testWidgets('the "This week" filter narrows the list by recency',
      (tester) async {
    await tester.pumpWidget(testApp(const HistoryView()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('This week'));
    await tester.pumpAndSettle();

    expect(find.text('Centaurus Mall'), findsOneWidget); // today, kept
    expect(find.text('Safa Gold Mall'), findsNothing); // 10 days ago, out
  });

  testWidgets('search filters and shows empty state when no match',
      (tester) async {
    await tester.pumpWidget(testApp(const HistoryView()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Centaurus');
    await tester.pumpAndSettle();
    expect(find.text('Safa Gold Mall'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });
}
