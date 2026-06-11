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

  /// The park orb body (150deg, luminous blue → deep navy-blue)
  static const LinearGradient orb = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xD95E96FF), // accentLight 85%
      Color(0xE62F56D2),
      Color(0xF21C2E78),
    ],
    stops: [0.0, 0.6, 1.0],
  );

  /// Active chip / selected state wash
  static const LinearGradient chipActive = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x524F8CFF), Color(0x2900F5FF)],
  );

  /// Cyan-tinted icon tiles (nav-card turn, find accents)
  static const LinearGradient cyanTile = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x3800F5FF), Color(0x294F8CFF)],
  );

  /// Blue-tinted icon tiles (location pins, vehicle art frame)
  static const LinearGradient accentTile = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x404F8CFF), Color(0x1A00F5FF)],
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
    colors: [Color(0x1FFFFFFF), Color(0x05FFFFFF), Color(0x00FFFFFF)],
    stops: [0.0, 0.28, 0.55],
  );
}
