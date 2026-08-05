import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// ParkMate gradient tokens — single source of truth.
///
/// All multi-stop fills from the design live here so screens and
/// widgets never compose raw gradients.
abstract final class AppGradients {
  // ───────────────────────── Canvas ──────────────────────────────
  /// Root background: radial glow top-right fading to deep navy.
  static const RadialGradient background = RadialGradient(
    center: Alignment(0.4, -1.2),
    radius: 1.4,
    colors: [AppColors.bgGlow, AppColors.bg0, AppColors.bgDeep],
    stops: [0.0, 0.55, 1.0],
  );

  /// Panel sheen across the screen body (165deg linear)
  static const LinearGradient panel = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.bgPanel, AppColors.bg0, AppColors.bgPanelDeep],
    stops: [0.0, 0.4, 1.0],
  );

  // ───────────────────────── Brand fills ─────────────────────────
  /// Primary button (135deg, blue → deep blue → teal overshoot)
  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.accentLight,
      AppColors.accentDeep,
      AppColors.tealBright,
    ],
    stops: [0.0, 0.55, 1.0],
  );

  /// Avatar tile (blue → violet)
  static const LinearGradient avatar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.accentLight, AppColors.violet],
  );

  /// Profile avatar (blue → violet → teal)
  static const LinearGradient avatarLg = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.accentLight, AppColors.violet, AppColors.teal],
    stops: [0.0, 0.7, 1.0],
  );

  /// The park orb body (150deg, luminous olive → deep olive)
  static const LinearGradient orb = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xD99DAD6B), // accentLight 85%
      Color(0xE66E7D45),
      Color(0xF23A4522),
    ],
    stops: [0.0, 0.6, 1.0],
  );

  /// Active chip / selected state wash (olive → amber)
  static const LinearGradient chipActive = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x528A9A5B), Color(0x29E0A94F)],
  );

  /// Amber-tinted icon tiles (nav-card turn, find accents)
  static const LinearGradient cyanTile = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x38E0A94F), Color(0x298A9A5B)],
  );

  /// Olive-tinted icon tiles (location pins, vehicle art frame)
  static const LinearGradient accentTile = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x408A9A5B), Color(0x1AE0A94F)],
  );

  /// Toggle switch track when on (blue → teal)
  static const LinearGradient switchOn = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.accentDeep, AppColors.teal],
  );

  /// Glass card top-edge sheen (the ::before overlay on .card)
  static const LinearGradient cardSheen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x1FFFFBF0), Color(0x05FFFBF0), Color(0x00FFFBF0)],
    stops: [0.0, 0.28, 0.55],
  );
}
