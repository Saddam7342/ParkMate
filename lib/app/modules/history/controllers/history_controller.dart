import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';

/// Vehicle kinds used for filtering history.
enum VehicleKind {
  car('Car'),
  bike('Bike'),
  bicycle('Bicycle');

  const VehicleKind(this.label);
  final String label;
}

/// One past parking session (mock).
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
  });

  final String group; // date bucket, e.g. "Today"
  final String place;
  final String meta;
  final String duration; // e.g. "1h 05m"
  final String durationSub; // e.g. "Rs 80" / "free" / "ongoing"
  final VehicleKind kind;
  final String tag; // vehicle name, e.g. "Tesla"
  final Color hue;
}

/// A date-grouped run of sessions, ready for the timeline.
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

/// View-model for the Parking History screen.
///
/// Holds mock sessions and the live search/filter UI state. Filtering
/// and grouping here are pure presentation transforms over mock data —
/// no persistence, no networking.
class HistoryController extends GetxController {
  final String title = 'History';
  final String summary = '12 parking sessions · 9h 36m total';

  // ─────────────────────────── Filters ───────────────────────────
  static const List<HistoryFilter> filters = [
    HistoryFilter('all', 'All'),
    HistoryFilter('car', 'Cars'),
    HistoryFilter('bike', 'Bikes'),
    HistoryFilter('bicycle', 'Bicycles'),
    HistoryFilter('week', 'This week'),
  ];

  final RxString activeFilter = 'all'.obs;
  final RxString query = ''.obs;

  void setFilter(String key) => activeFilter.value = key;
  void setQuery(String value) => query.value = value;

  // ──────────────────────────── Data ─────────────────────────────
  static const List<HistorySession> _all = [
    HistorySession(
      group: 'Today',
      place: 'Centaurus Mall',
      meta: 'Level 2 · Slot B-42 · photo + voice note',
      duration: '38m',
      durationSub: 'ongoing',
      kind: VehicleKind.car,
      tag: 'Tesla',
      hue: AppColors.accent,
    ),
    HistorySession(
      group: 'Today',
      place: 'Blue Area, Fazal-e-Haq Rd',
      meta: 'Street parking · meter #44',
      duration: '1h 05m',
      durationSub: 'Rs 80',
      kind: VehicleKind.car,
      tag: 'Tesla',
      hue: AppColors.cyan,
    ),
    HistorySession(
      group: 'Yesterday',
      place: 'F-7 Markaz, Street 12',
      meta: "Roadside · near Gloria Jean's",
      duration: '2h 10m',
      durationSub: 'free',
      kind: VehicleKind.car,
      tag: 'Tesla',
      hue: AppColors.accentLight,
    ),
    HistorySession(
      group: 'Yesterday',
      place: 'Safa Gold Mall',
      meta: 'Basement 1 · Slot C-17',
      duration: '55m',
      durationSub: 'Rs 50',
      kind: VehicleKind.bike,
      tag: 'MT-15',
      hue: AppColors.cyan,
    ),
    HistorySession(
      group: 'Monday, Jun 8',
      place: 'Islamabad Airport · P3',
      meta: 'Long stay · Row F · photo saved',
      duration: '9h 40m',
      durationSub: 'Rs 600',
      kind: VehicleKind.car,
      tag: 'Tesla',
      hue: AppColors.accent,
    ),
    HistorySession(
      group: 'Monday, Jun 8',
      place: 'F-9 Park, Gate 2',
      meta: 'Cycle stand · helmet locked',
      duration: '1h 30m',
      durationSub: 'free',
      kind: VehicleKind.bicycle,
      tag: 'Trek',
      hue: AppColors.accentLight,
    ),
    HistorySession(
      group: 'Last week',
      place: 'Giga Mall, DHA II',
      meta: 'Level 4 · Slot D-08',
      duration: '3h 20m',
      durationSub: 'Rs 100',
      kind: VehicleKind.car,
      tag: 'Tesla',
      hue: AppColors.accent,
    ),
    HistorySession(
      group: 'Last week',
      place: 'NUST H-12, Gate 10',
      meta: 'Visitor parking · near library',
      duration: '4h 02m',
      durationSub: 'free',
      kind: VehicleKind.bike,
      tag: 'MT-15',
      hue: AppColors.accentLight,
    ),
  ];

  // ─────────────────── Derived (reactive) state ──────────────────
  /// Sessions passing the active filter + search query, in order.
  List<HistorySession> get _filtered {
    final f = activeFilter.value;
    final q = query.value.trim().toLowerCase();
    return _all.where((s) {
      if (f == 'week') {
        if (s.group == 'Last week') return false;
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

  /// Filtered sessions bucketed into ordered date groups.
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

  // ───────────────────── Interaction stubs (no-op) ───────────────
  void onSort() {}
  void onSessionTap(HistorySession session) {}
}
