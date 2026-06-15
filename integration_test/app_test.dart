import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:parkmate/main.dart' as app;

/// End-to-end smoke + journey scaffolding.
///
/// Run on a device/emulator:
///   flutter test integration_test/app_test.dart
///
/// NOTE: ambient animations repeat forever, so [pumpAndSettle] will
/// time out — drive the UI with fixed `pump(Duration)` steps instead.
/// Flows that require OS permissions (GPS, camera, mic, notifications)
/// must be granted on the device first, or stubbed via a test flavour.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App boot', () {
    testWidgets('first launch plays the splash then shows onboarding',
        (tester) async {
      await app.main();
      // Splash runs ~2.6s; drive past it with fixed pumps (ambient loops
      // never settle, so pumpAndSettle would time out).
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      // Onboarding screen one + its CTA.
      expect(find.text('Continue'), findsOneWidget);
    });
  });

  // ───────────────────────── Journey checklist ─────────────────────────
  // The following flows are specified here as the integration contract.
  // They are device-dependent (permissions / sensors) and are intended to
  // run in CI against an emulator with permissions pre-granted.
  //
  // 1. SAVE PARKING FLOW
  //    Home → tap orb → (GPS fix) → Parking Saved shows the captured spot
  //    → spot is persisted (survives restart).
  // 2. FIND VEHICLE FLOW
  //    Saved → "Take Me Back" → Find → compass + live distance render →
  //    "Google Maps" opens the external app.
  // 3. (REMOVED) VEHICLE MANAGEMENT FLOW — the Garage tab and vehicle
  //    type/name management are unwired from the UI for now. The module
  //    (lib/app/modules/vehicles) is kept parked for easy reinstatement.
  // 4. HISTORY FLOW
  //    Save two spots → History lists both, grouped by date; search/filter
  //    narrow the list.
  // 5. NOTIFICATION FLOW
  //    Save → ongoing active-parking notification appears with the parked
  //    location and the "Take me to the car" / "I've found it" actions;
  //    cleared on completion.
  //
  // (REMOVED for the MVP-without-profile branch) Profile tab, AR
  // navigation and user name/avatar. Settings keep their defaults
  // (SettingsRepository); these flows live on the full-featured branch.
}
