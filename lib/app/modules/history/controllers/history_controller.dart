import 'package:get/get.dart';

import 'package:parkmate/app/core/utils/formatters.dart';
import 'package:parkmate/app/data/models/parking_spot.dart';
import 'package:parkmate/app/data/repositories/parking_repository.dart';
import 'package:parkmate/app/modules/shell/controllers/shell_controller.dart';

/// One past parking session, projected from a [ParkingSpot] (+ its
/// vehicle) for display.
class HistorySession {
  const HistorySession({
    required this.group,
    required this.place,
    required this.meta,
    required this.duration,
    required this.durationSub,
    required this.savedAt,
  });

  final String group;
  final String place;
  final String meta;
  final String duration;
  final String durationSub;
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

  final String title = 'History';

  static const List<HistoryFilter> filters = [
    HistoryFilter('all', 'All'),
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

    // The tab is kept alive in the shell's IndexedStack, so reload the
    // history each time it is re-selected — newly saved or just-completed
    // sessions then show up (and flip from "active" to "completed").
    if (Get.isRegistered<ShellController>()) {
      ever<int>(Get.find<ShellController>().currentIndex, (index) {
        if (index == ShellController.history) _load();
      });
    }
  }

  void _load() {
    final spots = _parking.history().valueOrNull ?? const <ParkingSpot>[];

    _sessions.assignAll(spots.map((s) {
      return HistorySession(
        group: dateGroup(s.savedAt),
        place: s.displayPlace,
        meta: s.displayDetail,
        duration: ageShort(s.savedAt),
        durationSub: s.isActive ? 'active' : 'completed',
        savedAt: s.savedAt,
      );
    }));
  }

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
      if (f == 'week' && now.difference(s.savedAt).inDays >= 7) {
        return false;
      }
      if (q.isNotEmpty &&
          !('${s.place} ${s.meta}'.toLowerCase().contains(q))) {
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
