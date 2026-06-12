import 'dart:convert';

import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/error/app_exception.dart';

/// Local persistence boundary, backed by Hive.
///
/// Owns three boxes — parking spots, vehicles and key/value settings —
/// and exposes typed JSON helpers. Repositories talk to this; nothing
/// else touches Hive directly. Lives for the whole app session.
class StorageService extends GetxService {
  static const String _parkingBoxName = 'parking_spots';
  static const String _vehiclesBoxName = 'vehicles';
  static const String _settingsBoxName = 'settings';

  late final Box<String> _parking;
  late final Box<String> _vehicles;
  late final Box<dynamic> _settings;

  /// Opens the Hive boxes. Must complete before the first frame.
  Future<StorageService> init() async {
    try {
      await Hive.initFlutter();
      _parking = await Hive.openBox<String>(_parkingBoxName);
      _vehicles = await Hive.openBox<String>(_vehiclesBoxName);
      _settings = await Hive.openBox<dynamic>(_settingsBoxName);
      return this;
    } catch (e) {
      throw StorageException('Could not open local storage.', e);
    }
  }

  // ─────────────────────── Collection helpers ────────────────────
  /// All JSON maps stored in a box, ignoring corrupt rows.
  List<Map<String, dynamic>> _readAll(Box<String> box) {
    final out = <Map<String, dynamic>>[];
    for (final raw in box.values) {
      try {
        out.add(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Skip unreadable rows rather than failing the whole read.
      }
    }
    return out;
  }

  List<Map<String, dynamic>> readParking() => _readAll(_parking);

  Future<void> putParking(String id, Map<String, dynamic> json) =>
      _write(_parking, id, json);

  Future<void> deleteParking(String id) => _delete(_parking, id);

  List<Map<String, dynamic>> readVehicles() => _readAll(_vehicles);

  Future<void> putVehicle(String id, Map<String, dynamic> json) =>
      _write(_vehicles, id, json);

  Future<void> deleteVehicle(String id) => _delete(_vehicles, id);

  Future<void> _write(Box<String> box, String key, Map<String, dynamic> json) async {
    try {
      await box.put(key, jsonEncode(json));
    } catch (e) {
      throw StorageException('Could not save data locally.', e);
    }
  }

  Future<void> _delete(Box<String> box, String key) async {
    try {
      await box.delete(key);
    } catch (e) {
      throw StorageException('Could not delete data locally.', e);
    }
  }

  // ───────────────────────── Settings (k/v) ──────────────────────
  T? readSetting<T>(String key, {T? fallback}) =>
      _settings.get(key, defaultValue: fallback) as T?;

  Future<void> writeSetting(String key, Object? value) async {
    try {
      await _settings.put(key, value);
    } catch (e) {
      throw StorageException('Could not save setting.', e);
    }
  }
}
