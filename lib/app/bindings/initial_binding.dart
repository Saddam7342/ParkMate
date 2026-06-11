import 'package:get/get.dart';

import '../data/services/haptic_service.dart';
import '../data/services/location_service.dart';
import '../data/services/storage_service.dart';

/// App-lifetime dependency graph, attached to GetMaterialApp via
/// `initialBinding:`. Three layers:
///
/// 1. Services (GetxService, permanent) — registered here.
/// 2. Repositories (fenix lazy singletons) — registered here as they
///    are introduced; recreated on demand if disposed.
/// 3. Controllers — NEVER registered here. Each screen module owns a
///    Binding co-located with its view (modules/<x>/bindings/) and
///    wires it on its GetPage, so controllers are created on
///    navigation and disposed on pop.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Services (live for the whole session) ──
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<HapticService>(HapticService(), permanent: true);

    // ── Repositories (lazy, resurrect if disposed) ──
    // Get.lazyPut<ParkingRepository>(
    //   () => ParkingRepository(Get.find<StorageService>()),
    //   fenix: true,
    // );
    // Get.lazyPut<VehicleRepository>(
    //   () => VehicleRepository(Get.find<StorageService>()),
    //   fenix: true,
    // );
  }
}
