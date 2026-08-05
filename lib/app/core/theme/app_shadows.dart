import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// ParkMate elevation & glow tokens — single source of truth.
///
/// Two structural depths (soft / deep) plus colored glows that give
/// the liquid-glass UI its luminosity. Blur sigma for backdrop
/// filters lives here too so glass stays consistent everywhere.
abstract final class AppShadows {
  // ───────────────────────── Structural depth ────────────────────
  /// --shadow-soft · default card depth (warm near-black)
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0xA6141005), // rgba(20,16,5,.65)
      offset: Offset(0, 18),
      blurRadius: 50,
      spreadRadius: -12,
    ),
  ];

  /// --shadow-deep · sheets, nav bar, toasts, dialogs
  static const List<BoxShadow> deep = [
    BoxShadow(
      color: Color(0xD9141005), // rgba(20,16,5,.85)
      offset: Offset(0, 30),
      blurRadius: 80,
      spreadRadius: -18,
    ),
  ];

  // ───────────────────────── Brand glows ─────────────────────────
  // Glow is deliberately restrained in the Olive theme — warm amber,
  // lower opacity than the original neon set.
  /// Primary button halo (warm amber, reduced)
  static const List<BoxShadow> accentGlow = [
    BoxShadow(
      color: Color(0x59E0A94F), // amber 35%
      offset: Offset(0, 14),
      blurRadius: 34,
      spreadRadius: -8,
    ),
  ];

  /// Small accent halo (avatar, play button, chips in "on" state)
  static const List<BoxShadow> accentGlowSm = [
    BoxShadow(
      color: Color(0x40E0A94F), // amber 25%
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -6,
    ),
  ];

  /// The park orb — layered olive depth + warm amber aura
  static const List<BoxShadow> orb = [
    BoxShadow(
      color: Color(0x996E7D45),
      offset: Offset(0, 26),
      blurRadius: 60,
      spreadRadius: -12,
    ),
    BoxShadow(
      color: Color(0x59E0A94F),
      blurRadius: 60,
      spreadRadius: -8,
    ),
  ];

  /// Success pulse (status dot, save confirmation halo)
  static const List<BoxShadow> successGlow = [
    BoxShadow(color: AppColors.success, blurRadius: 10),
  ];

  // Glass blur sigmas and the edge inner-highlight live in AppGlass —
  // they are glassmorphism concerns, not shadow concerns.
}
