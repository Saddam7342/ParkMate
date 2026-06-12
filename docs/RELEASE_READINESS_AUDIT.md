# ParkMate — Production Release Readiness Audit

**Auditor role:** Senior Flutter QA Architect / Mobile Test, Security, Performance, Accessibility & Release Engineering
**Build state at audit:** `flutter analyze` — clean (after P0 compile fix); `flutter test` — **60 passing** (52 unit + 8 widget).
**Verdict up front:** 🔴 **NOT releasable.** Do not submit tomorrow. See the Release Readiness Score (Phase 12).

> This audit is deliberately harsh. The brief was "assume it ships to both stores tomorrow." Judged against that bar, the app has multiple certain-failure blockers.

---

## Executive summary — the five things that will sink the submission

| # | Blocker | Effect | Phase |
|---|---------|--------|-------|
| 1 | **App did not compile** (Profile module half-integrated) | Fixed during this audit. Was a hard build failure. | 1 |
| 2 | **No iOS `Info.plist` usage strings / no Android permissions** | iOS **crashes** on first GPS/camera/mic request → **automatic App Store rejection**. Android plugins non-functional. | 5,6,9 |
| 3 | **4 of 6 screens still render mock data** (Home, Parking Saved, Find Vehicle, History) | The headline feature — actually saving & finding your car — **does not work end-to-end**. Only Vehicles + Profile are wired to the real data layer. | 1 |
| 4 | **No `flutter_local_notifications` Android desugaring / exact-alarm setup** | Build failure or no reminders on Android 12+. | 6 |
| 5 | **Default launcher icon, no privacy policy, no Data Safety / App Privacy declarations** | Both stores reject. Location + camera + mic mandate a privacy policy. | 9,12 |

---

# PHASE 1 — Testing Audit

## 1.1 Architecture as-built (ground truth)

```
lib/app/
├── core/         error/ (Result, AppException) · theme/ · animation/
├── data/
│   ├── models/         ParkingSpot, Vehicle, VehicleType
│   ├── services/       Storage(Hive) Location(geolocator) Compass Maps(url_launcher)
│   │                   Notification(fln+tz) Camera(image_picker) Audio(record+audioplayers)
│   │                   Permission(permission_handler) Haptic
│   └── repositories/   Parking, Vehicle, Settings   → return Result<T>
├── bindings/     InitialBinding (services + repos, permanent)
├── modules/      home · parking_saved · find_vehicle · history · vehicles · profile
└── routes/       AppRoutes / AppPages
```

**Integration status (critical):**

| Module | Controller wired to real data? | Notes |
|--------|-------------------------------|-------|
| Vehicles | ✅ Yes | `VehicleRepository` + `ParkingRepository` (sessions count) |
| Profile | ✅ Yes | `SettingsRepository` persistence + notification permission |
| **Home** | ❌ **Mock** | Static strings; orb does **not** save via repo or GPS |
| **Parking Saved** | ❌ **Mock** | Hard-coded spot; camera/voice not captured/persisted |
| **Find Vehicle** | ❌ **Mock** | Simulated heading/distance; **not** using `CompassService`/`LocationService`/`MapsService` |
| **History** | ❌ **Mock** | In-controller list, not `ParkingRepository` |

> The data/services/repositories layer is genuinely production-grade and tested. The **wiring of 4 screens to it was never completed.** This is the dominant functional risk.

## 1.2 What requires testing

| Category | Items | Testability |
|----------|-------|-------------|
| Business logic | History filter/group, vehicle default-selection, settings cycling, distance/bearing/ETA derivation | Pure → unit-testable ✅ |
| Controllers | `Vehicles`, `Profile` (wired) · `Home`, `Find`, `History`, `ParkingSaved` (mock) | GetX + mocktail ✅ |
| Services | Storage(Hive), Location, Compass, Maps, Notification, Camera, Audio, Permission | Need platform-channel mocks / integration ⚠️ |
| Repositories | Parking, Vehicle, Settings | Unit-testable with mocked Storage ✅ |
| Utilities/validators | `Result`/`guard`, model `fromJson`, **no input validators exist** | ✅ / gap |
| Widget trees | 6 screens + ~30 shared widgets + custom painters (compass, car, garage, success check) | Widget tests ✅ (disable animations) |
| Navigation | Tab shell **does not exist**; bottom nav non-functional; routes are isolated pages | Gap ⚠️ |
| User journeys | Save→Saved→Find; Add vehicle; History search; Settings persist | Integration ⚠️ |
| Security-sensitive | Location history (Hive plaintext), photo/voice files, permissions | Manual + review |
| Performance-sensitive | `Find` 60 ms Timer rebuilding painters; `History` non-lazy list; ambient anim controllers | Profiling |
| Accessibility | Icon-only buttons w/o semantics; sub-44 px targets; low-contrast tertiary text | Audit + tests |

## 1.3 Test Coverage Matrix

| Layer | Unit | Widget | Integration | Generated this audit | Remaining |
|-------|------|--------|-------------|----------------------|-----------|
| `Result` / `guard` | ✅ | — | — | `result_test.dart` | — |
| Models (ParkingSpot, Vehicle, VehicleType) | ✅ | — | — | 3 files | — |
| ParkingRepository | ✅ | — | — | `parking_repository_test.dart` | — |
| VehicleRepository | ✅ | — | — | `vehicle_repository_test.dart` | — |
| SettingsRepository | ✅ | — | — | `settings_repository_test.dart` | — |
| VehiclesController | ✅ | ✅ | — | unit + widget | — |
| ProfileController | ✅ | ⬜ | — | unit | widget |
| HomeController | ⬜ | ⬜ | ⬜ | — | **all** (after wiring) |
| FindVehicleController | ⬜ | ⬜ | ⬜ | — | **all** |
| HistoryController | ⬜ | ✅ | — | widget | unit |
| ParkingSavedController | ⬜ | ⬜ | — | — | all |
| Shared widgets | — | ✅ (Primary, Empty, BottomNav) | — | `shared_widgets_test.dart` | painters, glass, orb |
| Services (8) | ⬜ | — | ⬜ | — | **all** (channel mocks) |
| Journeys (6) | — | — | scaffold | `integration_test/app_test.dart` | full impl |

**Measured coverage today:** data layer ≈ high; **overall app ≈ 25–30 %** (services + 4 screens untested). **Target 90 % is not met** and cannot be until the 4 screens are wired and service channel-mocks are written. This audit delivers the **stable-core foundation** (60 tests) and the precise remaining backlog.

## 1.4 Risk Assessment

| Risk | Likelihood | Impact | Severity |
|------|-----------|--------|----------|
| iOS crash on permission request (no usage strings) | Certain | Crash + rejection | 🔴 P0 |
| Core save/find flow non-functional (mock screens) | Certain | App "doesn't work" | 🔴 P0 |
| Android build/notification failure (no desugaring/perms) | High | Build/feature fail | 🔴 P0 |
| Store rejection: default icon, no privacy policy/Data Safety | Certain | Rejection | 🔴 P0 |
| Location history stored unencrypted (PII) | Certain | Privacy/data-leak | 🟠 P1 |
| No tab shell — bottom nav dead | Certain | Broken UX | 🟠 P1 |
| Accessibility: unlabeled icon buttons, small targets, contrast | High | A11y rejection/UX | 🟠 P1 |
| No crash reporting / analytics | Certain | Blind in prod | 🟠 P1 |
| `Find` battery/CPU from 60 ms timer | Med | Battery drain | 🟡 P2 |
| Non-lazy History list at scale | Low now | Jank at scale | 🟡 P2 |

## 1.5 P0 / P1 / P2 issues (consolidated)

**P0 — release blockers**
1. ✅ *(fixed)* Compile failure in `profile_view.dart` / `profile_controller.dart`.
2. iOS `Info.plist` missing `NSLocationWhenInUseUsageDescription`, `NSCameraUsageDescription`, `NSMicrophoneUsageDescription` (+ `NSUserTrackingUsageDescription` if ads).
3. `AndroidManifest.xml` missing `INTERNET`, `ACCESS_FINE/COARSE_LOCATION`, `CAMERA`, `RECORD_AUDIO`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`, FLN receivers.
4. `flutter_local_notifications`: Android core-library **desugaring** + `minSdkVersion 21` not configured → build fails.
5. Home/Parking Saved/Find/History not wired → primary feature non-functional.
6. Default launcher icon + no app store assets.
7. No privacy policy URL; no Play **Data Safety** / Apple **App Privacy** declarations (location+camera+mic).

**P1 — high**
- Location history & media stored unencrypted (Hive plaintext, app-docs files).
- No tab shell; `GlassBottomNavigation` only on Home and switches nothing.
- Accessibility: icon-only `FloatingGlassButton`/orb/nav lack `Semantics` labels; touch targets 36–40 px; tertiary text contrast.
- No `ErrorWidget`/global error handling, no crash reporting (Crashlytics/Sentry).
- Permission *permanently-denied* path surfaces a message but offers no "Open Settings" deep link.

**P2 — medium**
- `Find` simulated loop is a 60 ms `Timer` rebuilding `CustomPaint` ~16×/s (battery).
- `HistoryView` builds all rows eagerly (`SliverChildListDelegate` over a `Column`).
- No `.obs` disposal concerns, but `AudioService`/`Find` timers must be verified cancelled on route pop.
- Fixed container heights may clip at large text scale (font-scaling overflow).

---

# PHASE 2 — Unit Tests (delivered)

Generated with `flutter_test` + `mocktail`, all passing:

```
test/
├── helpers/mocks.dart                         # mocktail doubles + FakePermissionService
└── unit/
    ├── core/result_test.dart                  # Ok/Err/when/map/guard/guardSync (happy+fail+edge)
    ├── models/parking_spot_test.dart          # round-trip, copyWith, boundaries (empty media, int→double)
    ├── models/vehicle_test.dart               # round-trip, defaults, unknown-type fallback
    ├── repositories/parking_repository_test.dart   # sort, empty, storage-failure→Err, save/delete
    ├── repositories/vehicle_repository_test.dart    # seed, default-first, empty-field fallback
    ├── repositories/settings_repository_test.dart   # defaults, persistence
    └── controllers/
        ├── vehicles_controller_test.dart      # load, empty, error, subtitle, sessionsFor, add+reload
        └── profile_controller_test.dart       # seed, spotsSaved, toggle+permission, cycling prefs
```

**Coverage approach:** happy path, failure path (`Err`), exceptions (`guard` wrapping), edge/boundary (empty strings, unknown enum, int/double coercion, empty garage). 

**Key reusable pattern discovered & documented:** GetX **services** (`extends GetxService`) cannot be mocktail-mocked and `Get.put`'d — their `onStart`/`onDelete` are final lifecycle fields left null by the mock, crashing `_startController`. Use a **subclassed recording fake** (`FakePermissionService`) instead. Plain repositories mock fine.

**Remaining unit work (to hit 90 %):** Home/Find/History/ParkingSaved controllers (after wiring); service tests for Location/Compass/Maps/Notification/Camera/Audio require `TestDefaultBinaryMessenger` channel stubs (e.g. mock `flutter.baseflow.com/geolocator`, `dev.fluttercommunity.plus/...`, `url_launcher`).

---

# PHASE 3 — Widget Tests (delivered + plan)

Delivered (`test/widget/`, passing): `history_view_test.dart` (render, filter-chip narrowing, search→empty-state), `vehicles_view_test.dart` (repo-driven render + empty state via mocked repos), `shared_widgets_test.dart` (PrimaryButton tap, EmptyStateWidget, GlassBottomNavigation index).

**Critical harness finding:** every screen embeds **infinitely-repeating** ambient animations (`GradientBackground`, `PulseAnimation`, blob drift). `pumpAndSettle()` **never returns** against them. The codebase honours `MediaQuery.disableAnimations`, so the shared `testApp()` harness wraps the screen with `disableAnimations: true` to make tests settle. **All widget/integration tests must use this** or fixed `pump(Duration)` steps.

**Per-screen widget-test checklist (remaining):**

| Screen | Render | Interaction | State | Error | Loading | Empty | Anim |
|--------|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Home | ⬜ | orb tap, nav | ⬜ | ⬜ | ⬜ | n/a | orb/float |
| Parking Saved | ⬜ | play voice, take-me-back | ⬜ | ⬜ | n/a | n/a | success check |
| Find Vehicle | ⬜ | maps row, AR, found | compass | ⬜ | ⬜ | n/a | compass |
| History | ✅ | ✅ | ✅ | ⬜ | ⬜ | ✅ | — |
| Vehicles | ✅ | add (modal) ⬜ | ✅ | ⬜ | ⬜ | ✅ | — |
| Profile | ⬜ | toggles, cycles | ⬜ | n/a | n/a | n/a | — |

---

# PHASE 4 — Integration Tests

`integration_test/app_test.dart` provides the binding + a boot smoke test + the **6-journey contract** (Save Parking, Find Vehicle, Vehicle Mgmt, History, Notification, Settings). These are **device/emulator-dependent** (sensors + permissions) and require either pre-granted permissions or a test flavour that injects fakes for `LocationService`/`CompassService`/`CameraService`/`AudioService`.

**Blocked until:** the 4 mock screens are wired (no real navigation/persistence to assert yet) and a tab shell exists for cross-tab journeys. Recommended: a `--dart-define=USE_FAKE_SENSORS=true` flavour binding so CI can run journeys headless.

---

# PHASE 5 — Location Testing

**Code review:** `LocationService.ensurePermission()` correctly distinguishes *disabled service* (`LocationDisabledException`), *denied*, and *deniedForever* (`PermissionDeniedException`). Good. **But none of it is reachable** — no screen calls it (Find/Home are mock). And it will **crash on iOS** without the usage string.

### Automated tests (to add, via geolocator channel mock)
| Scenario | Expected | How |
|----------|----------|-----|
| Permission granted | `current()` returns Position | stub `checkPermission→always`, `getCurrentPosition` |
| Permission denied | `PermissionDeniedException` | stub `requestPermission→denied` |
| Permanently denied | `PermissionDeniedException` ("Settings") | stub `→deniedForever` |
| GPS disabled | `LocationDisabledException` | stub `isLocationServiceEnabled→false` |
| Low accuracy | spot still saved, accuracy flagged | stub Position.accuracy high value |
| Timeout | `LocationException` | stub `getCurrentPosition` throws TimeoutException |
| Stream updates | distance recomputes | emit Position sequence |

### Manual scenarios (device matrix)
- [ ] First launch → permission prompt copy matches usage string.
- [ ] Deny → app shows recoverable error, no crash; "Open Settings" CTA.
- [ ] Permanently deny → CTA deep-links to Settings.
- [ ] Toggle GPS off mid-session → graceful error.
- [ ] Airplane mode (no internet) → GPS still works (no reverse-geocode dependency).
- [ ] Background/minimised/terminated → ParkMate does **not** need background location; **do not** request "Always" (Apple rejection magnet). Confirm only `WhenInUse`.
- [ ] Indoor/garage low-accuracy (the actual use case!) → verify last-known fallback.

---

# PHASE 6 — Notification Testing

**Code review:** `NotificationService` initialises tz + device zone (`flutter_timezone`), schedules `zonedSchedule(... exactAllowWhileIdle, absoluteTime)`, skips past times, and `cancel`/`cancelAll`. Solid logic. **Gaps:** Android needs core-library desugaring + `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` + receivers in manifest, and runtime `POST_NOTIFICATIONS` (Android 13+). iOS needs permission request on first enable (present). **Not invoked by any save flow** (Home is mock).

### Automated (channel mock `dexterous.../flutter_local_notifications`)
| Test | Expected |
|------|----------|
| schedule with future expiry | `zonedSchedule` called with `expiry − lead` |
| schedule already-past | no call (skipped) |
| lead boundary (== now) | skipped |
| cancel(id) / cancelAll | plugin called |
| permission denied | non-fatal, no throw |

### Manual checklist
- [ ] Foreground delivery (heads-up).
- [ ] Background delivery.
- [ ] App terminated delivery (exact alarm survives).
- [ ] Reboot persistence (needs `RECEIVE_BOOT_COMPLETED` + reschedule).
- [ ] Multiple concurrent reminders (unique ids — currently `spotId.hashCode`, **collision risk** → use a counter).
- [ ] Android 12 exact-alarm permission revoked → fallback to inexact.
- [ ] Tapping notification routes to the saved spot (payload not yet wired — gap).

---

# PHASE 7 — Storage Testing

**Code review:** `StorageService` (Hive) opens 3 boxes, stores JSON strings, **skips corrupt rows** on read (good resilience), wraps failures in `StorageException`. Repositories tested. Round-trip + corruption tolerance covered at the model/repo layer.

| Requirement | Status | Test |
|-------------|--------|------|
| Save parking persists | ✅ repo unit | `parking_repository_test` |
| Vehicle data persists | ✅ repo unit | `vehicle_repository_test` |
| Preferences persist | ✅ repo unit | `settings_repository_test` |
| History records | ✅ sort/empty | covered |
| Survives restart | ⬜ | integration (device) |
| **Corrupted data** | ✅ partial | `_readAll` skips bad JSON — add explicit test feeding a malformed row |
| Missing data | ✅ | defaults/empty covered |
| **Migration/versioning** | ❌ **none** | No schema version key. Add `schema_version` + migration on `init()` before v1.0. |

**Required additions:** (1) a Hive box-corruption integration test; (2) a `schema_version` migration scaffold; (3) decide on **encryption** (see Security) — migrating later is painful, so do it pre-launch.

---

# PHASE 8 — Performance

| Area | Finding | Fix |
|------|---------|-----|
| Startup | `main()` awaits Hive + notifications + tz before `runApp` → adds to cold start | Defer notification/tz init to post-first-frame; keep only Hive blocking |
| Navigation | GetX routes lightweight ✅ | — |
| Animations | Multiple repeating controllers per screen; **honour reduced-motion ✅** | Verify all `dispose()`; pause when route not visible |
| **Find loop** | `Timer.periodic(60ms)` updates `Rx` ~16×/s, rebuilding 3 `CustomPaint`s + Obx | Throttle to sensor cadence; use `RepaintBoundary` (compass already isolates); drive from real `CompassService` stream instead of synthetic timer |
| **History at scale** | `SliverChildListDelegate([Column(all rows)])` builds every row | Switch to `SliverList.builder` / lazy `ListView.builder` |
| Memory | Image capture copies to docs ✅; no thumbnail/cache eviction | Add max-history + photo cleanup on delete |
| Battery | Find timer + (future) GPS stream `distanceFilter:4` reasonable ✅ | Stop GPS stream when screen backgrounded |
| GPS impact | One-shot `high` accuracy is fine; ensure stream cancelled | `onClose` cancellation test |
| Large datasets | No pagination on history | Page or cap |

**Benchmarks to add:** cold-start TTI (<2 s target), frame build time on Find (≤16 ms), history scroll at 1 000 rows (no dropped frames), memory after 50 saves with photos.

---

# PHASE 9 — Security Review

| Surface | Finding | Severity | Recommendation |
|---------|---------|----------|----------------|
| Location history | Hive **plaintext** in app sandbox; precise lat/lng + timestamps = sensitive PII | 🟠 P1 | Encrypt box with key in `flutter_secure_storage` (`Hive.openBox(encryptionCipher:)`) |
| Local DB | Unencrypted; rooted/jailbroken extraction possible | 🟠 P1 | As above |
| Photos / voice notes | App-private docs dir (OK sandbox) but unencrypted, never purged | 🟡 P2 | Purge on spot delete; consider encryption |
| Permissions | Requests minimal set ✅; **must not** request background/Always location | 🟢 | Keep `WhenInUse` only |
| Network | Only `url_launcher` to maps; **no API calls / no secrets** ✅ | 🟢 | Confirm no analytics SDK leaks location |
| Notification data | Body includes place name → shows on lock screen | 🟡 P2 | Allow generic body; respect `setShowBadge`/visibility |
| Vehicle info | Plate/registration stored plaintext | 🟡 P2 | Encrypt with the same cipher |
| Privacy policy | **Absent** | 🔴 P0 | Mandatory for location+camera+mic on both stores |
| Data deletion | No "delete my data" path | 🟠 P1 | Add account/data wipe (Apple requires for accounts; good practice) |
| Build hardening | No obfuscation, no cert pinning (n/a no API), debug logs | 🟡 P2 | `flutter build --obfuscate --split-debug-info`; strip logs |

**Security test cases:** encrypted-box read/write; data wipe clears all boxes + media; permission-least-privilege assertion (no `ACCESS_BACKGROUND_LOCATION` in manifest); notification visibility on lock screen.

---

# PHASE 10 — Accessibility Audit

| Check | Finding | Severity |
|-------|---------|----------|
| Screen reader (TalkBack/VoiceOver) | **Icon-only buttons** (`FloatingGlassButton.icon`, orb, nav items, options `⋯`) have **no `Semantics` label** → announced as nothing/"button" | 🟠 P1 |
| | Custom painters (compass, car, garage, success) need `Semantics(label:)`/`excludeSemantics` | 🟠 P1 |
| Touch targets | Several at **36–40 px** (options button 38, nav icons, find icon 40) — below 44 (iOS) / 48 (Android) | 🟠 P1 |
| Color contrast | `textTertiary` = 50 % white on dark navy ≈ **3.5:1** — fails WCAG AA (4.5:1) for body; eyebrow labels borderline | 🟠 P1 |
| Color-blindness | Status conveyed by colour (green "Parked", cyan live) without icon/text redundancy in places | 🟡 P2 |
| Font scaling | Styles use `fontSize` (scales ✅) but many **fixed-height containers** (pills, tiles, nav 74 px, orb) will clip at 200 % | 🟠 P1 |
| Keyboard / focus | Custom `GestureDetector`s aren't focusable; no `FocusTraversal` | 🟡 P2 (mobile) |
| Reduced motion | **Honoured throughout ✅** (strength) | 🟢 |
| Dynamic type / bold text | Untested | 🟡 P2 |

**A11y tests to add:** `meetsGuideline(textContrastGuideline)`, `meetsGuideline(androidTapTargetGuideline)`, `meetsGuideline(iOSTapTargetGuideline)`, `meetsGuideline(labeledTapTargetGuideline)` over each screen (these will currently **fail** — that's the point).

**Fixes:** wrap icon buttons in `Semantics(button:true,label:'…')`; raise min target to 48; bump `textTertiary` to ~64 % opacity; make fixed pills use `min` constraints + `Flexible`.

---

# PHASE 11 — Device Compatibility Matrix

> The whole UI is a **fixed 390×844 phone mock**. Tablet/large-screen and landscape behaviour are unproven. The design centres a phone frame — on tablets this must adapt or letterbox.

| Platform | Device class | Must verify |
|----------|--------------|-------------|
| Android 10–14 | small (5", 360 dp) | text scale, pill wrap, orb `FittedBox` (already guards overflow ✅) |
| | medium (Pixel) | baseline |
| | large (6.7"+) | spacing rhythm |
| | tablet (10") | **layout not designed for width** — add max-content width or 2-pane |
| iOS | iPhone SE (small, no notch) | safe-area top, status bar |
| | standard (13/14/15) | baseline |
| | Pro / Pro Max | large |
| | **Dynamic Island** (14/15/16 Pro) | top inset overlap with greeting/header |
| | iPad | same width concern as Android tablet |

| Concern | Status |
|---------|--------|
| Resolutions / densities | `SafeArea` used ✅; custom painters scale to size ✅ |
| **Orientation** | App does **not** lock orientation; landscape layout unverified → **lock to portrait** (`SystemChrome.setPreferredOrientations`) or test landscape |
| Safe areas / notches | `SafeArea` present; floating nav bottom inset needs check on gesture-nav |
| Dynamic Island | Untested overlap risk |

**Action:** lock portrait for v1.0 (`DeviceOrientation.portraitUp`) unless landscape is explicitly designed; add a `maxWidth` clamp for tablets.

---

# PHASE 12 — Release Readiness Review

## Release Readiness Score: **34 / 100** 🔴

| Dimension | Score | Notes |
|-----------|------:|-------|
| Architecture | 8/10 | Clean MVC + repo/service + Result; strong |
| Code quality | 7/10 | Analyzer-clean, documented; but half-integrated |
| Functionality (works end-to-end) | 2/10 | Core save/find is mock |
| Unit testing | 6/10 | Solid stable-core; services + 4 controllers untested |
| Widget testing | 4/10 | Pattern + 3 files; 4 screens missing |
| Integration testing | 1/10 | Scaffold only; blocked on wiring |
| Native config | 0/10 | No permissions/usage strings/desugaring |
| Security/Privacy | 2/10 | Plaintext PII, no policy/declarations |
| Accessibility | 3/10 | Reduced-motion good; labels/contrast/targets fail |
| Performance | 6/10 | Mostly fine; Find timer + non-lazy history |
| Device compatibility | 4/10 | Portrait phone only; tablet/landscape unproven |
| Store assets/compliance | 1/10 | Default icon, no policy, no Data Safety/App Privacy |

**Weighted ≈ 34/100. Gate: FAIL.** Earliest realistic submission after the Critical + High lists below: **~2–3 focused weeks.**

## Critical (must fix before any submission)
1. Wire Home, Parking Saved, Find Vehicle, History to repositories/services (make the app actually work).
2. iOS `Info.plist` usage strings (location/camera/mic) — **applied in this audit** (verify copy).
3. Android manifest permissions + FLN receivers — **applied in this audit**; still need gradle **desugaring** + `minSdk 21`.
4. Launcher icon + splash; app display name.
5. Privacy policy URL; Play Data Safety + Apple App Privacy answers.
6. Unique notification ids (replace `hashCode`).

## High
7. Encrypt Hive (location/plate PII) + media purge on delete; "delete my data".
8. Build the tab shell so bottom nav works.
9. Accessibility: semantic labels, 48 px targets, contrast, font-scale-safe containers.
10. Crash reporting (Crashlytics/Sentry) + global `FlutterError`/`PlatformDispatcher.onError` handler.
11. "Open Settings" recovery for permanently-denied permissions.

## Medium
12. Find: drive from real compass stream; drop the 60 ms timer.
13. History: lazy `SliverList.builder`; pagination/cap.
14. Lock portrait (or design landscape); tablet max-width.
15. Hive `schema_version` + migration.
16. Service unit tests (channel mocks) + remaining controller/widget tests → 90 %.

## Low
17. Obfuscated release build; strip logs.
18. Notification lock-screen visibility setting.
19. Colour-blind redundancy (icon + colour for status).
20. Golden tests for the custom painters.

## Recommended fix order
**Week 1:** native config (perms/desugar/icon) → wire 4 screens → unique notif ids → smoke on real devices.
**Week 2:** encryption + privacy policy/declarations → tab shell → a11y pass → crash reporting.
**Week 3:** finish tests to 90 % → perf fixes → device matrix → store assets → release candidate.

---

### Appendix A — Tests delivered in this audit (all green)
`flutter test` → **60 passed** (52 unit + 8 widget). Files under `test/unit/`, `test/widget/`, `test/helpers/`, scaffold under `integration_test/`.

### Appendix B — Reusable testing notes
- Use `test/widget/test_harness.dart` (`testApp`) to disable ambient animations so `pumpAndSettle` settles.
- Mock **repositories** with mocktail; use **subclassed fakes** for GetX *services* (lifecycle fields).
- Register `VehicleType` fallback for `any()` matchers (`registerCommonFallbacks`).
