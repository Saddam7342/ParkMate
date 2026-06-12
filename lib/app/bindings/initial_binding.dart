import 'package:get/get.dart';

import '../data/repositories/parking_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/vehicle_repository.dart';
import '../data/services/audio_service.dart';
import '../data/services/camera_service.dart';
import '../data/services/compass_service.dart';
import '../data/services/haptic_service.dart';
import '../data/services/location_service.dart';
import '../data/services/maps_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/permission_service.dart';
import '../data/services/storage_service.dart';

/// App-lifetime dependency graph, attached to GetMaterialApp via
/// `initialBinding:`.
///
/// The async services ([StorageService], [NotificationService]) are
/// initialised in `main()` before `runApp` and registered here as
/// already-ready singletons. Synchronous services and the repositories
/// are registered here directly.
///
/// Controllers are NEVER registered here — each screen module owns its
/// own binding, so controllers are created on navigation and disposed
/// on pop.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Stateless / sync services ──
    Get.put<HapticService>(HapticService(), permanent: true);
    Get.put<PermissionService>(PermissionService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<CompassService>(CompassService(), permanent: true);
    Get.put<MapsService>(MapsService(), permanent: true);
    Get.put<AudioService>(AudioService(), permanent: true);
    Get.put<CameraService>(
      CameraService(Get.find<PermissionService>()),
      permanent: true,
    );

    // ── Repositories (depend on the already-initialised StorageService) ──
    final storage = Get.find<StorageService>();
    Get.put<ParkingRepository>(ParkingRepository(storage), permanent: true);
    Get.put<VehicleRepository>(VehicleRepository(storage), permanent: true);
    Get.put<SettingsRepository>(SettingsRepository(storage), permanent: true);
  }
}
