# ParkMate brand assets

The **Beacon** — two point-symmetric comet-arcs (blue `#3F7BF0–5E96FF`, cyan
`#00F5FF–2FC6E8`) orbiting a luminous node — is the single brand primitive.
Logo, app icon, mascot, splash and the in-app park orb are all the same shape
at different fidelities.

| File | Use |
|------|-----|
| `beacon_mark.svg` | Primary two-tone mark (no wordmark). The workhorse. |
| `beacon_mono.svg` | Single-colour mark via `currentColor` — tint per surface. |
| `wordmark.svg` | Two-tone `ParkMate` wordmark. Marketing / web only. |
| `logo_primary.svg` | Mark + wordmark + tagline lockup. Marketing / web only. |
| `favicon.svg` | Simplified mark (thick arcs, solid node) for 16–32px. |
| `app_icon_master.svg` | Full-bleed 1024² store icon source. |

## Colour tokens (from `lib/app/core/theme/app_colors.dart`)
- Identity blue: `accent #4F8CFF`, `accentLight #5E96FF`, `accentDeep #3F7BF0`
- Wayfinding cyan: `cyan #00F5FF`, `tealBright #2FC6E8`
- Node: white → `#9EFBFF` → cyan glow
- Canvas: `bg0 #0B1020`, deep `#070B16`
- Wordmark: "Park" `#F4F7FF`, "Mate" `#8DB4FF`

## Rules
- Clear space = 1× node diameter on all sides.
- Never recolour the arcs outside the blue/cyan system (except the mascot:
  green `#00E676/#7CFFB2` for success, slate `#3A4768/#56688F` at rest).
- Never add a drop shadow to the mark itself; depth comes from the surface.
- On light backgrounds use `beacon_mono.svg` with `currentColor: #0B1020`,
  or darken the gradient one stop.

## In-app rendering
The mark renders live via `BeaconPainter` (CustomPainter) so it can animate
(splash arc-draw, mascot orbit, success state). These SVGs are the source of
truth for design tools, web, favicon and store-icon generation — they are not
required at runtime. The wordmark in-app is a Flutter `Text` widget using the
platform font (matching `AppTextStyles`), not the SVG.

## Generating the app icon
```bash
# 1. Rasterise the master (needs a local SVG → PNG tool, e.g. resvg / Inkscape)
resvg assets/brand/app_icon_master.svg assets/brand/app_icon_master.png -w 1024 -h 1024
# 2. Add flutter_launcher_icons to dev_dependencies, then configure:
#    image_path: assets/brand/app_icon_master.png
#    (full-bleed; iOS/Android masks apply the corner radius)
# 3. flutter pub run flutter_launcher_icons
```
