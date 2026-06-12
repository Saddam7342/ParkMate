import 'package:mocktail/mocktail.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/settings_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';
import 'package:parkmate/app/data/services/permission_service.dart';
import 'package:parkmate/app/data/services/storage_service.dart';

/// Shared mocktail doubles for the data layer.
class MockStorageService extends Mock implements StorageService {}

class MockParkingRepository extends Mock implements ParkingRepository {}

class MockVehicleRepository extends Mock implements VehicleRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

/// PermissionService extends GetxService, whose lifecycle callbacks
/// (`onStart`/`onDelete`) are final fields set in the real constructor.
/// A mocktail mock leaves them null and crashes under `Get.put`, so we
/// use a recording fake that subclasses the real service instead.
class FakePermissionService extends PermissionService {
  int notificationRequests = 0;
  int cameraChecks = 0;
  int micChecks = 0;

  @override
  Future<bool> requestNotifications() async {
    notificationRequests++;
    return true;
  }

  @override
  Future<void> ensureCamera() async => cameraChecks++;

  @override
  Future<void> ensureMicrophone() async => micChecks++;
}

/// Registers fallback values for `any()` matchers on non-primitive args.
/// Call once from a test's `setUpAll`.
void registerCommonFallbacks() {
  registerFallbackValue(VehicleType.car);
}
