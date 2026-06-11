# ParkMate — Architecture

Flutter · GetX · MVC · dark-only "liquid glass" design system.
Derived from the approved design: `design-with-claude/outputs/ParkMate.html`.

---

## 1. Design system analysis

The prototype is built on four pillars:

1. **Liquid glass surfaces** — translucent white fills (8/12/16%) over a deep
   navy canvas, 1px white strokes (13/28%), heavy backdrop blur (34px), a top
   inner highlight, and a diagonal sheen overlay on every card.
2. **Layered depth** — two structural shadows (soft for cards, deep for
   floating chrome) plus colored glows (accent, cyan, success) that act as
   light sources, not elevation.
3. **Living background** — drifting radial blobs, floating particles, and a
   slow light sheen behind every screen. Ambient motion is reserved for the
   background and signature elements (orb, radar rings); controls only move
   when touched.
4. **Two-curve motion language** — a springy overshoot curve for user-driven
   motion and a confident ease-out for autonomous motion. Nearly every
   interaction pairs with a haptic.

Recurring patterns across all six screens: glass card, pill chip, glass icon
button, gradient primary button / ghost button, uppercase eyebrow labels,
screen header (big title + icon button), settings rows in grouped cards,
floating glass bottom nav, glass modal sheet with grab handle, toast, and a
top detect banner.

---

## 2. Folder structure (MVC + GetX)

```
lib/
├── main.dart                          # GetMaterialApp: theme + routes + initial binding
└── app/
    ├── bindings/
    │   └── initial_binding.dart       # app-lifetime services & repositories
    ├── core/
    │   ├── animation/
    │   │   ├── app_curves.dart        # spring / ease / confetti curves
    │   │   ├── app_durations.dart     # interaction + ambient durations
    │   │   └── app_transitions.dart   # GetX custom route transition
    │   ├── theme/
    │   │   ├── app_colors.dart        # color tokens
    │   │   ├── app_typography.dart    # type scale
    │   │   ├── app_spacing.dart       # spacing scale + layout presets
    │   │   ├── app_radius.dart        # corner radii
    │   │   ├── app_shadows.dart       # shadows, glows, blur sigmas
    │   │   ├── app_gradients.dart     # brand gradients
    │   │   └── app_theme.dart         # ThemeData assembly (+ barrel export)
    │   └── utils/                     # formatters (durations, distance), validators
    ├── data/                          # ── M (model layer) ──
    │   ├── models/                    # ParkingSession, Vehicle, UserProfile, …
    │   ├── repositories/              # ParkingRepository, VehicleRepository, …
    │   └── services/
    │       ├── storage_service.dart   # persistence boundary
    │       ├── location_service.dart  # GPS / compass boundary
    │       └── haptic_service.dart    # centralized haptics
    ├── modules/                       # ── V + C, one module per screen ──
    │   ├── shell/                     # bottom nav host (IndexedStack of tabs)
    │   ├── home/
    │   ├── parking_saved/
    │   ├── find_vehicle/
    │   ├── history/
    │   ├── vehicles/
    │   └── profile/
    │       └── (each) bindings/ · controllers/ · views/
    ├── routes/
    │   ├── app_routes.dart            # route-name constants
    │   └── app_pages.dart             # GetPage registry
    └── widgets/                       # shared design-system widgets
        ├── buttons/   ├── cards/   ├── feedback/
        ├── inputs/    ├── layout/  ├── navigation/
        └── effects/
```

**Module convention** (applies to every future screen — scales to 50+):

```
modules/<feature>/
├── bindings/<feature>_binding.dart     # lazyPut controller (+ scoped deps)
├── controllers/<feature>_controller.dart
└── views/
    ├── <feature>_view.dart             # GetView<FeatureController>
    └── widgets/                        # view-private widgets only
```

A widget graduates from `views/widgets/` to `app/widgets/` the moment a second
module needs it.

---

## 3. Design tokens

| System     | File                 | Contents |
|------------|----------------------|----------|
| Color      | `app_colors.dart`    | backgrounds (bg0 `#0B1020` → bgDeep), accent blues (`#4F8CFF` family), cyan `#00F5FF`, semantic (success/warning/danger + light variants), 3-tier text, glass fills, strokes, tinted fills |
| Typography | `app_typography.dart`| display 52 → navLabel 10; heavy weights (w700–800), tight heading tracking, wide uppercase micro-labels, tabular figures for timers |
| Spacing    | `app_spacing.dart`   | 4-pt scale (4→44), screen insets (20 / 62 / 130), card padding, gaps, tap-target sizes, EdgeInsets presets |
| Radius     | `app_radius.dart`    | xs 14 · sm 18 · md 24 · lg 28 · xl 36 · full 999 + component radii (iconButton 16, nav 30) |
| Shadow     | `app_shadows.dart`   | soft / deep structural shadows, accent & orb glows, success pulse, blur sigmas (34 / 20 / 8), inner-highlight color |
| Gradient   | `app_gradients.dart` | background, panel, primary button, orb, avatars, chip-active, icon tiles, switch track, card sheen |

Rules enforced by the tokens:
- **No hardcoded colors** — only `AppColors` / `AppGradients`.
- **No hardcoded spacing** — only `AppSpacing` scale & presets.
- **No hardcoded type** — only `AppTypography` styles (or `Theme.of(context).textTheme`).
- Raw values appear exactly once, in `core/theme/`.

---

## 4. Theme architecture

`AppTheme.dark` (the only theme — the product is dark by design) maps tokens
onto Material so framework widgets inherit the system: ColorScheme, TextTheme,
input decoration (18px radius glass fields with focus ring), switch theme
(blue→teal track), transparent sheet/dialog/appbar chrome, `NoSplash` (the
design uses scale feedback, not ripples). `app_theme.dart` is also the barrel
export — views import one file to reach every token.

---

## 5. Animation architecture

- **`AppCurves`** — `spring` Cubic(.34, 1.56, .64, 1) for user-triggered
  motion; `ease` Cubic(.22, 1, .36, 1) for autonomous motion; `confetti`;
  `ambient` for loops.
- **`AppDurations`** — interaction tier (150–900ms: presses, sheets, toasts,
  orb save, check-draw) and ambient tier (2.2s–24s: dot pulse, radar, glow
  breathing, orb float, sheen, blob drifts) plus toast hold time.
- **`AppRouteTransition`** — GetX `CustomTransition` reproducing the
  prototype's view change (fade + 16px rise + 0.98→1 scale in; fade + drift
  out), registered globally on `GetMaterialApp` and reusable per `GetPage`.
- **Policy from the design**: ambient animation belongs to backgrounds and
  signature elements only; controls animate exclusively on interaction; all
  loops respect `MediaQuery.disableAnimations` (reduced motion).

---

## 6. Shared widgets (to build in `app/widgets/`)

| Category    | Widget                | Source in design |
|-------------|-----------------------|------------------|
| cards       | `GlassCard`           | `.card` — glass fill, stroke, blur, sheen, soft shadow, optional press-scale (`lift`) |
| cards       | `MetaChip`            | `.meta-chip` — label-over-value tile |
| cards       | `StatTriplet`         | `.vstats` — divided 3-stat row |
| buttons     | `PrimaryButton`       | `.btn.primary` — gradient fill + glow + spring press |
| buttons     | `GhostButton`         | `.btn.ghost` — glass fill |
| buttons     | `GlassIconButton`     | `.iconbtn` — 44px glass square, scale-press |
| buttons     | `AppChip`             | `.chip` — pill, selectable (gradient `on` state) |
| buttons     | `DashedAddButton`     | `.addv` — dashed-border add row |
| navigation  | `GlassBottomNav`      | `.bnav` — floating glass dock, 5 items |
| navigation  | `ScreenHeader`        | `.shead` — h1 + subtitle + trailing icon button |
| navigation  | `SectionLabel`        | `.eyebrow` / `.dgroup` — uppercase label, optional fade rule |
| inputs      | `AppTextField`        | `.field` — labeled glass input with focus ring |
| inputs      | `SearchField`         | `.search` — icon + hint pill |
| inputs      | `AppSwitch`           | `.switch` — spring thumb, gradient track |
| inputs      | `SegmentedOptionRow`  | `.type-row` — icon+label option tiles |
| layout      | `SettingsGroup` / `SettingsTile` | `.setgroup` / `.setrow` — grouped rows: icon tile, label+sub, value/switch |
| layout      | `ListRowTile`         | `.rrow` / `.hcard` — pin/thumb + title/sub + trailing |
| layout      | `EmptyState`          | `.empty` — floating illustration + title + sub |
| feedback    | `AppToast`            | `.toast` — bottom glass pill (GetX overlay helper) |
| feedback    | `DetectBanner`        | `.detect` — top spring-in prompt with yes/no |
| feedback    | `GlassSheet`          | `.sheet` — grab handle, glass body, spring-up (Get.bottomSheet wrapper) |
| feedback    | `GlassDialog`         | `.overlay` / `.ovl-card` — blurred veil + spring card |
| feedback    | `StatusBadge`         | `.vstatus` — tinted pill with `PulsingDot` |
| feedback    | `PulsingDot`          | `.dot` — live indicator |
| effects     | `LivingBackground`    | `.bgfx` — blobs + particle canvas + sheen, parallax |
| effects     | `RadarRings`          | `.orb-rings` — expanding sonar circles |
| effects     | `ParkOrb`             | `.orb` — signature save button: float idle, squash-save, ripple |
| effects     | `ProgressRing`        | `.tring` — timer arc with center label |
| effects     | `AnimatedCheck`       | `.checkwrap` — stroke-drawn ring + checkmark |
| effects     | `ConfettiBurst`       | save celebration — brand-palette dot burst |
| effects     | `WaveformPlayer`      | `.voice-card` — play button + animated bars |

---

## 7. Routing architecture (GetX Navigation)

- **`AppRoutes`** — string constants; the only legal way to name a route.
- **`AppPages`** — one `GetPage` per screen with its `Binding` and the shared
  custom transition.
- **Shell pattern** — `/` hosts `ShellView`: the floating `GlassBottomNav`
  over an `IndexedStack` of the five tabs (Home, Find, History, Garage,
  Profile). `ShellController` owns the active-tab index; tab switches are
  state changes (matching the prototype's cross-fade), not route pushes, so
  tab state survives switching.
- **Full-screen flows** are real routes pushed over the shell:
  `/parking-saved` (post-save confirmation), and later AR navigation,
  add-vehicle, paywall, onboarding, detail screens.
- Overlays (toast, detect banner, sheet, dialog) are GetX overlays, not routes.

```
/                  ShellView ── tabs: home · find-vehicle · history · vehicles · profile
/parking-saved     ParkingSavedView   (full-screen push)
…future            /onboarding · /parking-detail · /add-vehicle · /ar-navigation · /pro
```

## 8. GetX bindings architecture (DI)

| Layer | Lifetime | Where | How |
|-------|----------|-------|-----|
| Services (`StorageService`, `LocationService`, `HapticService`) | app session | `InitialBinding` | `Get.put(permanent: true)` |
| Repositories (`ParkingRepository`, `VehicleRepository`, …) | on demand, resurrectable | `InitialBinding` | `Get.lazyPut(fenix: true)` |
| Controllers | route lifetime | module binding on its `GetPage` | `Get.lazyPut` |

Dependency direction: **View → Controller → Repository → Service**. Views
never touch repositories; controllers never touch platform plugins.

---

## 9. Conventions

- Views are `GetView<XController>`; reactive state via `Rx`/`Obx`, no
  `setState` in module views.
- `Get.toNamed(AppRoutes.x)` only — never raw strings, never `Get.to(Widget)`.
- Every interactive widget pairs press feedback (spring scale) with
  `HapticService`.
- File naming: `snake_case`, suffixed `_view` / `_controller` / `_binding`.
- One screen = one module = one commit-sized unit; nothing else needs to
  change to add a screen except its `GetPage` line.
