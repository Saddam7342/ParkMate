import 'package:get/get.dart';

/// Local persistence boundary (parking sessions, vehicles, prefs).
///
/// Lives for the whole app session — registered in InitialBinding.
/// Swap the backing store (GetStorage / Hive / SQLite) without
/// touching controllers: they only see this interface.
class StorageService extends GetxService {
  Future<StorageService> init() async {
    // TODO: open the backing store before the first frame.
    return this;
  }
}
