# ParkMate 🅿️

> Never lose your car again.

ParkMate is a Flutter app that saves where you parked — location, floor, slot,
a photo and a voice note — in one tap, then guides you back with a live compass
and distance. This repository contains the **design system and architecture
foundation**: a fully-tokenised, dark "liquid-glass" UI kit built on GetX + MVC,
ready for screens to be layered on top.

The visual language is derived from an approved high-fidelity prototype:
[`design-with-claude/outputs/ParkMate.html`](design-with-claude/outputs/ParkMate.html).

---

## ✨ Design language

A dark-only **liquid-glass** system:

- **Frosted surfaces** — translucent white fills over a deep navy canvas, hairline
  strokes, heavy backdrop blur, an edge inner-highlight and a diagonal sheen.
- **Layered depth** — two structural shadows plus coloured glows (accent, cyan,
  success) that read as light sources rather than elevation.
- **Living background** — drifting colour blobs behind every screen.
- **Two-curve motion** — a springy overshoot for anything you touch, a confident
  ease-out for anything that moves on its own. Ambient motion is reserved for the
  background and signature elements; controls move only on interaction. Everything
  respects the platform reduced-motion setting.

---

## 🧱 Tech stack

| Concern              | Choice                                |
| -------------------- | ------------------------------------- |
| UI                   | Flutter (Material 3, dark theme)      |
| State / DI / Routing | [GetX](https://pub.dev/packages/get)  |
| Architecture         | MVC (modules of View · Controller · Binding) |

---

## 📐 Architecture at a glance

Full write-up: [`ARCHITECTURE.md`](ARCHITECTURE.md).

```
lib/
├── main.dart                      # GetMaterialApp: theme + routes + initial binding
└── app/
    ├── bindings/                  # app-lifetime DI (InitialBinding)
    ├── core/
    │   ├── animation/             # tokens, route transition + reusable animations
    │   └── theme/                 # design tokens (colors, type, spacing, …)
    ├── data/
    │   ├── models/  repositories/ # the "M" of MVC
    │   └── services/              # storage · location · haptics
    ├── modules/                   # one folder per screen: views/ controllers/ bindings/
    │   ├── shell/  home/  parking_saved/
    │   ├── find_vehicle/  history/
    │   └── vehicles/  profile/
    ├── routes/                    # AppRoutes (names) + AppPages (GetPage registry)
    └── widgets/                   # shared design-system components
```

**Dependency direction:** `View → Controller → Repository → Service`.
Services are permanent singletons; controllers are created lazily per route via a
module's `Binding` and disposed on pop. Tabs live inside a shell `IndexedStack`,
so switching tabs is a state change, not a route push.

---

## 🎨 Design tokens — `lib/app/core/theme/`

No hardcoded colours, spacing or type anywhere outside this folder.

| Token         | File                  |
| ------------- | --------------------- |
| Colours       | `app_colors.dart`     |
| Typography    | `app_text_styles.dart`|
| Spacing       | `app_spacing.dart`    |
| Radius        | `app_radius.dart`     |
| Shadows/glows | `app_shadows.dart`    |
| Gradients     | `app_gradients.dart`  |
| Glassmorphism | `app_glass.dart`      |
| Theme         | `app_theme.dart` (Material mapping + barrel export) |

---

## 🧩 Shared widgets — `lib/app/widgets/`

Import the kit via `widgets/widgets.dart`.

`GlassContainer` · `LiquidGlassCard` · `FloatingGlassButton` · `GlowingOrbButton`
· `GlassBottomNavigation` · `SectionHeader` · `StatusCard` · `DistanceCard`
· `ParkingTimerCard` · `EmptyStateWidget` · `AnimatedCounter` · `GradientBackground`
· `PulsingDot`

---

## 🎞️ Animation system — `lib/app/core/animation/`

Import via `animation/animations.dart`. All built on two shared engines
(`AmbientBuilder`, `EntranceBuilder`) so controller and reduced-motion logic is
written once.

`FadeInAnimation` · `SlideUpAnimation` · `FloatAnimation` · `PulseAnimation`
· `GlowAnimation` · `RippleEffectAnimation` · `ScaleTapAnimation`
· `CompassRotationAnimation`

---

## 🚀 Getting started

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Generate platform scaffolding (android/ios/web/…).
#    This repo ships the lib/ foundation only; run this once to add targets.
flutter create .

# 3. Static analysis (the foundation passes with zero issues)
flutter analyze

# 4. Run
flutter run
```

**Requirements:** Flutter SDK `>=3.4.0 <4.0.0`.

---

## 🗺️ Status & roadmap

- [x] Project architecture & folder structure
- [x] Design tokens (colour, type, spacing, radius, shadow, gradient, glass)
- [x] Theme + Material mapping
- [x] Shared widget library
- [x] Reusable animation system
- [x] Routing & GetX bindings skeleton
- [ ] Screens — Home · Parking Saved · Find Vehicle · History · Vehicles · Profile
- [ ] Data layer (models, repositories, persistence)

Screens are intentionally **not** implemented yet — the foundation is built first
so all six screens share one consistent, scalable design system.

---

## 📄 License

No license has been chosen yet. Until one is added, all rights are reserved by the
repository owner.
