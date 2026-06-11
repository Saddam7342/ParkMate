import 'package:flutter/material.dart';

/// ParkMate color tokens — single source of truth.
///
/// Extracted from the approved design (liquid-glass dark UI).
/// Never reference raw Color(0x...) values outside this file.
abstract final class AppColors {
  // ───────────────────────── Backgrounds ─────────────────────────
  /// --bg0 · root canvas
  static const Color bg0 = Color(0xFF0B1020);

  /// --bg1 · raised canvas
  static const Color bg1 = Color(0xFF111827);

  /// Deepest edge of background gradients
  static const Color bgDeep = Color(0xFF070B16);

  /// Top tint of the radial background glow
  static const Color bgGlow = Color(0xFF15203C);

  /// Phone-body gradient stops
  static const Color bgPanel = Color(0xFF0D1428);
  static const Color bgPanelDeep = Color(0xFF0A0F1D);

  /// Surfaces for sheets / dialogs (used with high opacity over blur)
  static const Color sheetSurface = Color(0xFF151E39);
  static const Color dialogSurface = Color(0xFF16203C);
  static const Color toastSurface = Color(0xFF10182E);
  static const Color navSurface = Color(0xFF10172C);
  static const Color bannerSurface = Color(0xFF141C34);

  // ───────────────────────── Brand / accent ──────────────────────
  /// --accent · primary brand blue
  static const Color accent = Color(0xFF4F8CFF);
  static const Color accentLight = Color(0xFF5E96FF);
  static const Color accentBright = Color(0xFF7FA8FF);
  static const Color accentDeep = Color(0xFF3F7BF0);
  static const Color accentDarkest = Color(0xFF2A4FB8);

  /// --cyan · secondary accent (live / wayfinding)
  static const Color cyan = Color(0xFF00F5FF);
  static const Color tealBright = Color(0xFF2FC6E8);
  static const Color teal = Color(0xFF00C8D8);

  /// Violet used in avatar / blob gradients
  static const Color violet = Color(0xFF7A5CFF);
  static const Color violetDeep = Color(0xFF5E40FF);

  // ───────────────────────── Semantic ────────────────────────────
  /// --ok
  static const Color success = Color(0xFF00E676);
  static const Color successLight = Color(0xFF7CFFB2);

  /// --warn
  static const Color warning = Color(0xFFFFB547);
  static const Color sunny = Color(0xFFFFD66B);

  /// --danger
  static const Color danger = Color(0xFFFF5C7A);
  static const Color dangerLight = Color(0xFFFF8FA8);

  // ───────────────────────── Text ────────────────────────────────
  /// --txt · primary text
  static const Color textPrimary = Color(0xFFF4F7FF);

  /// --txt-2 · secondary text (72%)
  static const Color textSecondary = Color(0xB8EEF3FF);

  /// --txt-3 · tertiary text (50%)
  static const Color textTertiary = Color(0x80EEF3FF);

  /// Link / interactive blue text tints
  static const Color textLink = Color(0xFF8DB4FF);
  static const Color textLinkSoft = Color(0xFFA9C6FF);
  static const Color navActive = Color(0xFF9CC0FF);
  static const Color proTag = Color(0xFFBBD4FF);

  /// On-gradient (always-white) text
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color onLight = Color(0xFF10204A);

  // ───────────────────────── Glass & strokes ─────────────────────
  /// --glass / --glass-2 / --glass-3
  static const Color glass = Color(0x14FFFFFF); // white 8%
  static const Color glass2 = Color(0x1FFFFFFF); // white 12%
  static const Color glass3 = Color(0x29FFFFFF); // white 16%

  /// --stroke / --stroke-hi
  static const Color stroke = Color(0x21FFFFFF); // white 13%
  static const Color strokeHi = Color(0x47FFFFFF); // white 28%

  /// Hairline row dividers (white 6–7%)
  static const Color divider = Color(0x0FFFFFFF);

  /// Press / hover wash on rows
  static const Color pressedWash = Color(0x0DFFFFFF);

  // ───────────────────────── Tinted fills ────────────────────────
  static const Color accentFill = Color(0x294F8CFF); // accent 16%
  static const Color accentFillSoft = Color(0x1A4F8CFF); // accent 10%
  static const Color accentStroke = Color(0x594F8CFF); // accent 35%
  static const Color cyanFill = Color(0x2400F5FF); // cyan 14%
  static const Color cyanStroke = Color(0x8000F5FF); // cyan 50%
  static const Color successFill = Color(0x1F00E676); // success 12%
  static const Color successStroke = Color(0x5200E676); // success 32%

  /// Text-selection highlight
  static const Color selection = Color(0x594F8CFF);
}
