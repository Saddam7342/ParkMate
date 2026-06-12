import 'package:get/get.dart';

/// View-model for the Home screen.
///
/// Holds **mock presentation data only** — no business logic, no
/// services, no persistence. When the data layer lands, these fields
/// become reactive bindings onto repositories; the views won't change.
class HomeController extends GetxController {
  // ─────────────────────────── Greeting ──────────────────────────
  final String greetingWord = 'Good Evening';
  final String greetingName = 'Saddam';
  final String greetingDate = 'Thursday, June 11';
  final String userInitial = 'S';

  // ─────────────────────────── Weather ───────────────────────────
  final String temperature = '24°';
  final String weatherSummary = 'Clear night · Islamabad';

  // ───────────────────────── Vehicle status ──────────────────────
  final String vehicleStatus = 'Parked · Safe';
  final String vehicleName = 'Tesla Model 3';
  final String vehicleLocation = 'Centaurus Mall · Level 2 · B-42';
  final String savedAgo = '23 min';

  // ────────────────────────── Park orb ───────────────────────────
  final String orbLabel = "I've Parked";
  final String orbHint = 'Location, floor and photo — saved in one tap';

  // ───────────────────────── Distance widget ─────────────────────
  final num distanceMeters = 742;
  final String distanceCaption = '≈ 9 min walk · head north-east';

  // ─────────────────────────── Timer widget ──────────────────────
  /// Fraction of meter remaining (0–1).
  final double timerProgress = 0.6;
  final String timerLabel = '1h 12m';
  final String timerCaption = 'Expires in';

  // ─────────────────────────── Recent list ───────────────────────
  final List<RecentParking> recent = const [
    RecentParking(
      place: 'Centaurus Mall',
      detail: 'Level 2 · Slot B-42',
      when: '23 min ago',
    ),
    RecentParking(
      place: 'F-7 Markaz, Street 12',
      detail: "Roadside · near Gloria Jean's",
      when: 'Yesterday',
    ),
    RecentParking(
      place: 'Islamabad Airport · P3',
      detail: 'Long stay · Row F',
      when: 'Mon',
    ),
  ];

  // ─────────────────────── Bottom navigation ─────────────────────
  /// Active tab index. Home is index 0. Purely visual for now — the
  /// shell will own real tab switching later.
  final RxInt navIndex = 0.obs;

  void onNavTap(int index) => navIndex.value = index;

  // ───────────────────── Interaction stubs (no-op) ───────────────
  // Wired to the UI so taps are live; behaviour arrives with the data
  // layer and routing. Intentionally empty — no business logic here.
  void onParkPressed() {}
  void onAvatarPressed() {}
  void onFindPressed() {}
  void onVehicleCardPressed() {}
  void onSeeAllRecent() {}
  void onRecentPressed(RecentParking item) {}
}

/// Immutable mock model for a recent parking row.
class RecentParking {
  const RecentParking({
    required this.place,
    required this.detail,
    required this.when,
  });

  final String place;
  final String detail;
  final String when;
}
