import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/core/utils/formatters.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/models/vehicle.dart';
import 'package:parkmate/app/data/models/vehicle_type.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/data/repositories/vehicle_repository.dart';

/// One past parking session, projected from a [ParkingSpot] (+ its
/// vehicle) for display.
class HistorySession {
  const HistorySession({
    required this.group,
    required this.place,
    required this.meta,
    required this.duration,
    required this.durationSub,
    required this.kind,
    required this.tag,
    required this.hue,
    required this.savedAt,
  });

  final String group;
  final String place;
  final String meta;
  final String duration;
  final String durationSub;
  final VehicleType kind;
  final String tag;
  final Color hue;
  final DateTime savedAt;
}

/// A date-grouped run of sessions.
class HistoryGroup {
  const HistoryGroup(this.title, this.sessions);
  final String title;
  final List<HistorySession> sessions;
}

/// A selectable filter pill.
class HistoryFilter {
  const HistoryFilter(this.key, this.label);
  final String key;
  final String label;
}

/// History view-model — projects the real [ParkingRepository] history
/// into searchable, filterable, date-grouped sessions.
class HistoryController extends GetxController {
  final ParkingRepository _parking = Get.find();
  final VehicleRepository _vehicles = Get.find();

  final String title = 'History';

  static const List<HistoryFilter> filters = [
    HistoryFilter('all', 'All'),
    HistoryFilter('car', 'Cars'),
    HistoryFilter('bike', 'Bikes'),
    HistoryFilter('bicycle', 'Bicycles'),
    HistoryFilter('week', 'This week'),
  ];

  final RxString activeFilter = 'all'.obs;
  final RxString query = ''.obs;
  final RxList<HistorySession> _sessions = <HistorySession>[].obs;

  void setFilter(String key) => activeFilter.value = key;
  void setQuery(String value) => query.value = value;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  void _load() {
    final spots = _parking.history().valueOrNull ?? const <ParkingSpot>[];
    final vehicles = _vehicles.all().valueOrNull ?? const <Vehicle>[];
    final byId = {for (final v in vehicles) v.id: v};

    _sessions.assignAll(spots.map((s) {
      final v = byId[s.vehicleId];
      final kind = v?.type ?? VehicleType.car;
      return HistorySession(
        group: dateGroup(s.savedAt),
        place: s.displayPlace,
        meta: s.displayDetail,
        duration: ageShort(s.savedAt),
        durationSub: s.hasPhoto
            ? 'photo'
            : (s.hasVoiceNote ? 'voice' : 'saved'),
        kind: kind,
        tag: v?.shortName ?? 'Vehicle',
        hue: _hueFor(kind),
        savedAt: s.savedAt,
      );
    }));
  }

  Color _hueFor(VehicleType type) => switch (type) {
        VehicleType.car => AppColors.accent,
        VehicleType.bike => AppColors.cyan,
        VehicleType.bicycle => AppColors.accentLight,
      };

  // ─────────────────────────── Summary ───────────────────────────
  String get summary {
    final n = _sessions.length;
    return n == 0 ? 'No parking sessions yet' : '$n parking ${n == 1 ? 'session' : 'sessions'}';
  }

  // ─────────────────── Derived (reactive) state ──────────────────
  List<HistorySession> get _filtered {
    final f = activeFilter.value;
    final q = query.value.trim().toLowerCase();
    final now = DateTime.now();
    return _sessions.where((s) {
      if (f == 'week') {
        if (now.difference(s.savedAt).inDays >= 7) return false;
      } else if (f != 'all' && s.kind.name != f) {
        return false;
      }
      if (q.isNotEmpty &&
          !('${s.place} ${s.meta} ${s.tag}'.toLowerCase().contains(q))) {
        return false;
      }
      return true;
    }).toList();
  }

  List<HistoryGroup> get groups {
    final out = <HistoryGroup>[];
    for (final s in _filtered) {
      if (out.isEmpty || out.last.title != s.group) {
        out.add(HistoryGroup(s.group, [s]));
      } else {
        out.last.sessions.add(s);
      }
    }
    return out;
  }

  bool get isEmpty => _filtered.isEmpty;

  bool get _searching => query.value.trim().isNotEmpty;

  String get emptyTitle =>
      _searching ? 'Nothing found' : 'No parking sessions yet';

  String get emptyMessage => _searching
      ? 'No spots match "${query.value.trim()}". Try another place or vehicle.'
      : 'Your parking story starts with one tap of the orb.';

  // ───────────────────── Interaction stubs ───────────────────────
  void onSort() {}
  void onSessionTap(HistorySession session) {}
}
