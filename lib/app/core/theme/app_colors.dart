import 'package:flutter/material.dart';

/// ParkMate color tokens — single source of truth.
///
/// "Olive Grove" theme: a warm, earthy, editorial re-skin of the
/// original liquid-glass UI. Canvas is a warm olive-charcoal (not navy,
/// never black), primary is a muted sage/olive, and the energetic
/// "live / wayfinding" accent is a warm amber-gold. Surfaces are matte
/// with a warm hairline; glow is spent sparingly on live elements only.
///
/// Token NAMES are unchanged from the original theme so the whole app
/// re-skins by swapping values here — nothing downstream needs editing.
/// A few names are semantic hold-overs (`cyan` now = amber, `violet`
/// now = clay/terracotta); the value is authoritative, the name is
/// legacy. Never reference raw Color(0x...) values outside this file.
abstract final class AppColors {
  // ───────────────────────── Backgrounds ─────────────────────────
  /// --bg0 · root canvas (warm olive-charcoal)
  static const Color bg0 = Color(0xFF1A1B12);

  /// --bg1 · raised canvas
  static const Color bg1 = Color(0xFF24261A);

  /// Deepest edge of background gradients
  static const Color bgDeep = Color(0xFF101008);

  /// Top tint of the radial background glow (warm olive)
  static const Color bgGlow = Color(0xFF2E3120);

  /// Phone-body gradient stops
  static const Color bgPanel = Color(0xFF1E2015);
  static const Color bgPanelDeep = Color(0xFF141509);

  /// Surfaces for sheets / dialogs (used with high opacity over blur)
  static const Color sheetSurface = Color(0xFF282A1C);
  static const Color dialogSurface = Color(0xFF2A2C1E);
  static const Color toastSurface = Color(0xFF20221A);
  static const Color navSurface = Color(0xFF1E2016);
  static const Color bannerSurface = Color(0xFF26281B);

  // ───────────────────────── Brand / accent ──────────────────────
  /// --accent · primary brand (muted sage / olive)
  static const Color accent = Color(0xFF8A9A5B);
  static const Color accentLight = Color(0xFF9DAD6B);
  static const Color accentBright = Color(0xFFB4C285);
  static const Color accentDeep = Color(0xFF6E7D45);
  static const Color accentDarkest = Color(0xFF4A5530);

  /// --cyan · secondary accent (live / wayfinding). Now warm amber-gold
  /// — the one energetic hue, reserved for "happening now" moments.
  static const Color cyan = Color(0xFFE0A94F);
  static const Color tealBright = Color(0xFFD79A46);
  static const Color teal = Color(0xFFC98A3E);

  /// Warm clay / terracotta used in avatar & ambient blob gradients
  /// (legacy token name `violet`).
  static const Color violet = Color(0xFFC17F59);
  static const Color violetDeep = Color(0xFFA8623C);

  // ───────────────────────── Semantic ────────────────────────────
  /// --ok · fresh leaf-green, kept distinct from the olive brand
  static const Color success = Color(0xFF8FBF4F);
  static const Color successLight = Color(0xFFB8E084);

  /// --warn
  static const Color warning = Color(0xFFE0A94F);
  static const Color sunny = Color(0xFFF0C36B);

  /// --danger · warm brick red (earthy, not neon pink)
  static const Color danger = Color(0xFFC75D4A);
  static const Color dangerLight = Color(0xFFE08974);

  // ───────────────────────── Text ────────────────────────────────
  /// --txt · primary text (warm cream)
  static const Color textPrimary = Color(0xFFF4F1E6);

  /// --txt-2 · secondary text (~75% warm cream)
  static const Color textSecondary = Color(0xC0F0EBDA);

  /// --txt-3 · tertiary text (~50% warm cream)
  static const Color textTertiary = Color(0x80F0EBDA);

  /// Link / interactive text tints (light olive)
  static const Color textLink = Color(0xFFBFCB8F);
  static const Color textLinkSoft = Color(0xFFD3DBAE);
  static const Color navActive = Color(0xFFB4C285);
  static const Color proTag = Color(0xFFCBD6A0);

  /// On-gradient (always-white) text
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color onLight = Color(0xFF211F12);

  // ───────────────────────── Glass & strokes ─────────────────────
  /// --glass / --glass-2 / --glass-3 · warm-white translucent fills
  static const Color glass = Color(0x14FFFBF0); // warm white 8%
  static const Color glass2 = Color(0x1FFFFBF0); // warm white 12%
  static const Color glass3 = Color(0x29FFFBF0); // warm white 16%

  /// --stroke / --stroke-hi
  static const Color stroke = Color(0x24FFFBF0); // warm white 14%
  static const Color strokeHi = Color(0x47FFFBF0); // warm white 28%

  /// Hairline row dividers
  static const Color divider = Color(0x14FFFBF0);

  /// Press / hover wash on rows
  static const Color pressedWash = Color(0x0FFFFBF0);

  // ───────────────────────── Tinted fills ────────────────────────
  static const Color accentFill = Color(0x298A9A5B); // accent 16%
  static const Color accentFillSoft = Color(0x1A8A9A5B); // accent 10%
  static const Color accentStroke = Color(0x598A9A5B); // accent 35%
  static const Color cyanFill = Color(0x24E0A94F); // amber 14%
  static const Color cyanStroke = Color(0x80E0A94F); // amber 50%
  static const Color successFill = Color(0x1F8FBF4F); // success 12%
  static const Color successStroke = Color(0x528FBF4F); // success 32%

  /// Text-selection highlight
  static const Color selection = Color(0x598A9A5B);
}
