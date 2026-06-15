# Liquid-Glass Design System & Motion Reference

A portable spec for the dark, glassmorphic, "liquid glass" look and the
motion language behind it. Extracted from a shipping Flutter app
(ParkMate) but written so you can recreate the *feel* in any project,
any framework. Every value here is the real, in-use value.

> **The one-paragraph feel.** A deep navy canvas lit by a soft radial
> glow. Content floats on frosted-glass slabs with a 1px luminous edge,
> a diagonal sheen, and a long soft shadow — so everything reads as a
> physical pane catching light. Type is tight and heavy. Color is mostly
> monochrome blue with a single electric-cyan accent for "live /
> wayfinding." Nothing on screen is fully still: backgrounds drift,
> signature elements breathe, and anything you touch springs. Motion
> uses exactly **two curves** — a playful spring for interaction, a
> confident glide for everything autonomous.

---

## 1. Design DNA (the rules that make it cohere)

1. **Dark-only, navy not black.** Base canvas `#0B1020`, deepest edge
   `#070B16`. Pure black is never used.
2. **One accent, with meaning.** Brand blue `#4F8CFF` = identity/primary.
   Electric cyan `#00F5FF` = live / navigation / "happening now." Don't
   add a third hue casually.
3. **Glass = 4 ingredients, always together** (see §7): translucent fill
   + 1px stroke + backdrop blur + edge lighting (sheen + inner highlight).
4. **Depth is shadow + glow, never borders-as-boxes.** Cards lift with a
   long soft shadow; brand elements emit a colored halo.
5. **Heavy, tight type.** Headings `w800`, negative letter-spacing.
   Labels `w700`, wide positive tracking, sentence case (not ALL CAPS in
   copy; uppercase reserved for micro status pills).
6. **Two motion curves only.** Spring for touch, ease for autonomous.
7. **Ambient motion is a privilege.** Only backgrounds and *signature*
   elements loop. Controls animate on interaction, never idly.
8. **Reduced motion is non-negotiable.** Every loop stops and every
   entrance jumps to its final state under `disableAnimations`.

---

## 2. Color tokens

### Backgrounds
| Token | Hex | Use |
|---|---|---|
| `bg0` | `#0B1020` | Root canvas |
| `bg1` | `#111827` | Raised canvas / surface |
| `bgDeep` | `#070B16` | Deepest edge of bg gradients |
| `bgGlow` | `#15203C` | Top tint of the radial background glow |
| `bgPanel` / `bgPanelDeep` | `#0D1428` / `#0A0F1D` | Panel gradient stops |
| `sheetSurface` | `#151E39` | Bottom sheets |
| `dialogSurface` | `#16203C` | Dialogs |
| `navSurface` | `#10172C` | Floating nav bar |
| `toastSurface` | `#10182E` | Toasts |

### Brand / accent
| Token | Hex | Use |
|---|---|---|
| `accent` | `#4F8CFF` | Primary brand blue |
| `accentLight` | `#5E96FF` | Lighter blue (gradients) |
| `accentBright` | `#7FA8FF` | Brightest blue tint |
| `accentDeep` | `#3F7BF0` | Deep blue (gradient end) |
| `accentDarkest` | `#2A4FB8` | Darkest blue |
| `cyan` | `#00F5FF` | Secondary accent — live / wayfinding |
| `tealBright` / `teal` | `#2FC6E8` / `#00C8D8` | Cyan→teal gradient ramp |
| `violet` / `violetDeep` | `#7A5CFF` / `#5E40FF` | Avatar / blob gradients only |

### Semantic
| Token | Hex | Use |
|---|---|---|
| `success` / `successLight` | `#00E676` / `#7CFFB2` | OK, parked, confirmation |
| `warning` / `sunny` | `#FFB547` / `#FFD66B` | Caution |
| `danger` / `dangerLight` | `#FF5C7A` / `#FF8FA8` | Error, destructive |

### Text (note the alpha-baked tiers)
| Token | Value | Use |
|---|---|---|
| `textPrimary` | `#F4F7FF` | Primary text |
| `textSecondary` | `#B8EEF3FF` (≈72%) | Secondary text |
| `textTertiary` | `#80EEF3FF` (≈50%) | Hints, captions |
| `textLink` / `textLinkSoft` | `#8DB4FF` / `#A9C6FF` | Interactive blue text |
| `onAccent` | `#FFFFFF` | Text on gradient fills |

### Glass & strokes (white-alpha)
| Token | Value | = |
|---|---|---|
| `glass` / `glass2` / `glass3` | `#14FFFFFF` / `#1FFFFFFF` / `#29FFFFFF` | white 8% / 12% / 16% fills |
| `stroke` / `strokeHi` | `#21FFFFFF` / `#47FFFFFF` | white 13% / 28% borders |
| `divider` | `#0FFFFFFF` | white ~6% hairline rows |
| `pressedWash` | `#0DFFFFFF` | press/hover wash |

### Tinted fills (for icon tiles, chips, status pills)
| Token | Value | = |
|---|---|---|
| `accentFill` / `accentFillSoft` | `#294F8CFF` / `#1A4F8CFF` | accent 16% / 10% |
| `accentStroke` | `#594F8CFF` | accent 35% |
| `cyanFill` / `cyanStroke` | `#2400F5FF` / `#8000F5FF` | cyan 14% / 50% |
| `successFill` / `successStroke` | `#1F00E676` / `#5200E676` | success 12% / 32% |

> **Rule:** never reference raw hex outside the token file. Everything
> above lives in one `AppColors` source of truth.

---

## 3. Gradients

All multi-stop fills are centralized; screens never compose raw gradients.

| Token | Geometry | Stops |
|---|---|---|
| `background` | radial, center `(0.4, -1.2)`, radius 1.4 | `bgGlow → bg0 → bgDeep` @ `0 / .55 / 1` |
| `panel` | linear, TL→BR | `bgPanel → bg0 → bgPanelDeep` @ `0 / .4 / 1` |
| `primaryButton` | linear, TL→BR | `accentLight → accentDeep → tealBright` @ `0 / .55 / 1` |
| `orb` | linear, TL→BR | `#D95E96FF → #E62F56D2 → #F21C2E78` @ `0 / .6 / 1` |
| `accentTile` | linear, TL→BR | `#404F8CFF → #1A00F5FF` (blue→cyan, low alpha) |
| `cyanTile` | linear, TL→BR | `#3800F5FF → #294F8CFF` |
| `avatar` / `avatarLg` | linear, TL→BR | `accentLight → violet [→ teal]` |
| `cardSheen` | linear, TL→BR | white `12% → 2% → 0` @ `0 / .28 / .55` |
| `chipActive` | linear, TL→BR | `#524F8CFF → #2900F5FF` |

---

## 4. Typography

Platform system font (SF Pro / Roboto / Segoe UI Variable) — `fontFamily: null`.
Weights skew heavy; headings get negative tracking, labels get wide positive
tracking. Numerals that change (timers, distances) use **tabular figures** so
they don't jitter.

| Token | Size | Weight | Letter-spacing | Use |
|---|---|---|---|---|
| `display` | 52 | 800 | −1.6 | Big readout (distance) · tabular |
| `h1` | 30 | 800 | −0.8 | Screen header |
| `greeting` | 27 | 800 | −0.7 | Home greeting |
| `h2` | 25 | 800 | −0.6 | Hero titles |
| `h3` | 22 | 800 | −0.5 | Dialog / profile titles |
| `h4` | 19 | 800 | −0.35 | Card / sheet titles |
| `titleLg` | 16.5 | 800 | −0.3 | List item titles |
| `button` | 16 | 700 | +0.2 | Button labels |
| `titleMd` | 15 | 800 | 0 | Inline values, input text |
| `body` | 14.5 | 600 | 0 | Primary body |
| `bodySm` | 13.5 | 500 | 0 | Secondary body |
| `caption` | 12.5 | 600 | 0 | Chips, helper text |
| `captionSm` | 12 | 500 | 0 | Timestamps, metadata |
| `eyebrow` | 11.5 | 700 | +1.6 | Uppercase section label |
| `statusPill` | 11.5 | 800 | +0.8 | Uppercase status (PARKED · SAFE) |
| `micro` | 10.5 | 700 | +1.1 | Micro labels / tags |
| `navLabel` | 10 | 600 | +0.3 | Bottom-nav labels |

---

## 5. Spacing & layout

Loose 4-pt rhythm with generous gutters. Never hardcode `EdgeInsets`.

| Token | px | | Layout token | px |
|---|---|---|---|---|
| `xxs` | 4 | | `screenH` (gutter) | 20 |
| `xs` | 8 | | `screenTop` | 62 |
| `sm` | 12 | | `screenBottom` (clears nav) | 130 |
| `md` | 16 | | `cardPadding` | 20 |
| `lg` | 20 | | `gridGap` | 14 |
| `xl` | 24 | | `listGap` | 12 |
| `xxl` | 32 | | `ctaGap` | 11 |
| `xxxl` | 44 | | `buttonV / buttonH` | 17 / 22 |

Component sizes: icon button `44` (min tap target), avatar `48` (home) /
`74` (profile), signature orb `168`, nav height `74` + margin `14`.

---

## 6. Radius

| Token | px | Use |
|---|---|---|
| `xs` | 14 | Tiny tiles, row pins |
| `sm` | 18 | Inputs, thumbnails |
| `md` | 24 | Widgets, primary buttons |
| `lg` | 28 | Hero cards |
| `xl` | 36 | Modal sheets / dialogs |
| `full` | 999 | Pills, chips |
| `iconButton` | 16 | Glass icon button |
| `nav` | 30 | Floating bottom nav |

---

## 7. Elevation: shadows & glows

Two structural depths + colored brand glows. This is what sells the float.

| Token | Color | Offset | Blur | Spread |
|---|---|---|---|---|
| `soft` (default card) | `rgba(2,6,23,.65)` | `(0,18)` | 50 | −12 |
| `deep` (sheets/nav/dialogs) | `rgba(2,6,23,.85)` | `(0,30)` | 80 | −18 |
| `accentGlow` (primary button) | accent 55% | `(0,14)` | 34 | −8 |
| `accentGlowSm` | accent 50% | `(0,10)` | 24 | −6 |
| `orb` (layer 1) | `#993F7BF0` | `(0,26)` | 60 | −12 |
| `orb` (layer 2, aura) | `#5200F5FF` | `(0,0)` | 60 | −8 |
| `successGlow` | `success` | `(0,0)` | 10 | 0 |

Negative spread + large blur + downward offset = the signature "lifted,
soft, not boxy" depth. Brand glows reuse the element's own hue at ~50–55%.

---

## 8. Glassmorphism recipe (the core look)

A liquid-glass surface = **four** ingredients layered together. Miss one
and it looks flat or fake.

1. **Translucent fill** — white `8%` (`glass`), up to `16%` for emphasis.
2. **1px stroke** — white `13%` (`stroke`), `28%` (`strokeHi`) for elevated chrome.
3. **Backdrop blur** — the frosted effect, with a saturation boost:
   - Heavy `34` (cards, sheets, nav, dialogs)
   - Light `20` (chips, buttons, inputs)
   - Veil `8` (dimming behind a modal)
   - Saturation `1.6×` baked into the blur.
4. **Edge lighting** — two overlays that catch light:
   - **Inner highlight:** a 1px top line, white `14%` (`#24FFFFFF`).
   - **Diagonal sheen:** the `cardSheen` gradient (white `12%→2%→0`)
     across the top-left.

> Flutter note: backdrop blur can't live in a `BoxDecoration` — it must be
> a `BackdropFilter` widget wrapping the slab. The fill/stroke/radius/shadow
> are the decoration; the blur + sheen + highlight are composited on top.
> Build one `GlassContainer` primitive and never hand-roll glass again.

**Elevated chrome** (nav bar, sheets, toasts) bends the recipe: a more
opaque tinted fill (e.g. `navSurface` @ 72%), brighter `strokeHi`, and the
`deep` shadow.

---

## 9. Motion system

### Curves — only two do the heavy lifting
| Token | Cubic-bézier | Personality | Use |
|---|---|---|---|
| `spring` | `(.34, 1.56, .64, 1)` | Overshoot / bounce | **Anything the user touches** |
| `ease` | `(.22, 1, .36, 1)` | Confident glide | **Everything autonomous** (entrances, transitions) |
| `confetti` | `(.16, .8, .4, 1)` | Decelerate | Particle flights |
| `ambient` | `easeInOut` | Symmetric breathe | Looping ambient motion |

### Durations — two tiers
**Interaction (fast, user-triggered):**
| Token | ms | Use |
|---|---|---|
| `xFast` | 150 | Hairline state (color/border) |
| `fast` | 300 | Chips, toggles, row press |
| `press` | 350 | Buttons, icon scale |
| `medium` | 450 | View fade-in, overlays |
| `pageTransition` | 550 | Route slide+scale |
| `sheet` | 600 | Modal spring-up |
| `toast` | 500 | Toast in/out |
| `orbSave` | 900 | Signature save squash-and-pop |

**Ambient (slow loops that make the UI feel alive):**
| Token | ms / s | Use |
|---|---|---|
| `dotPulse` | 2200 | Status-dot breathe |
| `radar` | 3200 | Radar rings |
| `glowPulse` | 4 s | Glow breathing |
| `orbFloat` | 5400 | Orb idle float |
| `floaty` | 5 s | Empty-state art float |
| `sheen` | 9 s | Light sweep across screen |
| `blobDrift1–4` | 16 / 21 / 19 / 24 s | Background blobs (staggered) |

> **Policy:** ambient motion belongs to backgrounds + signature elements
> only. Controls animate exclusively on interaction.

---

## 10. Animation primitives (the reusable widgets)

Two shared "engines" power everything, so no widget re-implements
controller lifecycle or reduced-motion handling:

- **`EntranceBuilder`** — plays a single `0→1` eased ramp **once** on
  mount, after an optional `delay`. Under reduced motion it jumps to the
  final state (`t=1`) — entrances must never leave content hidden.
- **`AmbientBuilder`** — owns one repeating controller (ping-pong by
  default), passes the eased loop value to a builder. Under reduced
  motion it stops and returns the child untouched (zero per-frame cost).
  Child is passed through `AnimatedBuilder` so it's built once, not per
  frame.

Built on those:

| Widget | Engine | Behavior | Key params (defaults) |
|---|---|---|---|
| `FadeInAnimation` | Entrance | Fades in once | `duration medium`, `delay 0`, `ease` |
| `SlideUpAnimation` | Entrance | Slides up `offset` px **+** fades | `offset 24`, `pageTransition`, `fade true` |
| `ScaleTapAnimation` | (interaction) | Springs to `pressedScale` on press, back on release | `pressedScale .96` (icons ~.88), `press`, `spring` |
| `FloatAnimation` | Ambient | Bobs ±`amplitude` px forever | `amplitude 5`, `axis vertical`, `orbFloat` |
| `GlowAnimation` | Ambient | Breathes a colored halo (blur + opacity) | blur `12→28`, opacity `.35→.75`, `glowPulse` |
| `PulseAnimation` | Ambient | Scales and/or fades in lockstep | scale `1→1.04`, opacity `1→1`, `dotPulse` |
| `RippleEffectAnimation` | Ambient | N expanding, fading rings (radar) | `ringCount 3`, `cyan`, `radar`, linear, no reverse |
| `CompassRotationAnimation` | (target) | Eases to a target angle the **shortest way** (no 360° spin at the 0° wrap) | `duration 120ms`, linear |

**Stagger pattern** (lists/sections): give each item an increasing
`delay` on `SlideUpAnimation`/`FadeInAnimation`, e.g.
`delay: Duration(milliseconds: 60 * index)`.

```dart
// Entrance, staggered
SlideUpAnimation(delay: Duration(milliseconds: 60 * i), offset: 16, child: card);

// Tactile press (the universal feedback)
ScaleTapAnimation(onTap: save, child: PrimaryButton(...));

// Ambient signature
FloatAnimation(child: orb);
GlowAnimation(color: AppColors.success, shape: BoxShape.circle, child: dot);
RippleEffectAnimation(child: orb);          // radar behind the orb

// Live needle from a sensor stream
CompassRotationAnimation(angle: bearingRadians, child: Needle());
```

---

## 11. Route transitions

The signature page change: incoming view **fades in while translating up
~16px and scaling from 0.98 → 1**; outgoing view fades while drifting up.
Both halves use the `ease` curve, `pageTransition` (550ms) duration.

```dart
// Register once on the app, or per-route.
GetMaterialApp(
  customTransition: AppTransitions.route,     // the fade+slide+scale above
  transitionDuration: AppTransitions.duration,
);
// Sheet-style routes spring up from the bottom: Transition.downToUp.
```

---

## 12. Reduced-motion policy (do not skip)

Honor the platform `disableAnimations` flag everywhere:

- **Entrances** → jump to final state (`t = 1`). Never leave hidden.
- **Ambient loops** → stop the controller, render the child statically.
- **Interaction** (press scale) → stays responsive; just settles quickly
  instead of looping.
- **Background drift / blobs** → paused.

Both shared engines already do this, so any widget built on them inherits
it for free. Check `MediaQuery.maybeOf(context)?.disableAnimations`.

---

## 13. Living background

Every screen sits on a `GradientBackground`: the `background` radial
gradient + 3–4 large, soft, low-opacity **color blobs** (accent, cyan,
violet, success) that drift on staggered 16–24s loops (`blobDrift*`),
each offset by a phase so they never move in lockstep. Blobs are
decorative, `IgnorePointer`, clipped, and paused under reduced motion.
This is what gives the dark UI its sense of depth and life — it's subtle;
you feel it more than see it.

---

## 14. Porting checklist (recreating this in a new app)

1. **Drop in the token files** as the single source of truth:
   `colors`, `gradients`, `typography`, `spacing`, `radius`, `shadows`,
   `glass`, `animations`. Rename freely; keep the *values*.
2. **Build one `GlassContainer` primitive** (fill + stroke + blur + sheen
   + inner highlight + shadow) and one `GradientBackground`. 90% of the
   look comes from these two.
3. **Map tokens onto the framework theme** so native widgets (inputs,
   dialogs, selection) inherit the system automatically — but render
   custom surfaces (glass) by reading tokens directly.
   - Dark theme, `splashFactory = none` (the design uses scale, not ripple),
     transparent dialog/sheet/appbar backgrounds (they're custom glass).
4. **Adopt the two-curve / two-tier motion rule** and the two shared
   animation engines. Wire reduced-motion once, in the engines.
5. **Hold the line on the DNA (§1):** navy-not-black, one accent with
   meaning, glass = 4 ingredients, depth = shadow+glow, heavy tight type,
   ambient motion only on backgrounds + signature elements.

### Minimal token starter (Flutter, adapt as needed)
```dart
abstract final class T {
  // Color
  static const bg0 = Color(0xFF0B1020);
  static const accent = Color(0xFF4F8CFF);
  static const cyan = Color(0xFF00F5FF);
  static const txt = Color(0xFFF4F7FF);
  static const glass = Color(0x14FFFFFF);   // white 8%
  static const stroke = Color(0x21FFFFFF);  // white 13%
  // Motion
  static const spring = Cubic(0.34, 1.56, 0.64, 1.0); // touch
  static const ease   = Cubic(0.22, 1.0, 0.36, 1.0);  // autonomous
  static const press  = Duration(milliseconds: 350);
  static const glow   = Duration(seconds: 4);
  // Glass
  static const blurHeavy = 34.0;
  static const blurLight = 20.0;
  static const innerHighlight = Color(0x24FFFFFF); // white 14%
}
```

---

*Generated from the ParkMate codebase — values are authoritative as of
this commit. When the source tokens change, regenerate this file.*
