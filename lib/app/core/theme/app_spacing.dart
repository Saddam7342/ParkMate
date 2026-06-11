import 'package:flutter/widgets.dart';

/// ParkMate spacing tokens — single source of truth.
///
/// The design breathes on a loose 4-pt rhythm with generous screen
/// gutters. Never hardcode EdgeInsets / SizedBox values in views.
abstract final class AppSpacing {
  // ───────────────────────── Scale ───────────────────────────────
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 44;

  // ───────────────────────── Layout ──────────────────────────────
  /// Horizontal screen gutter (view padding: 62px 20px 130px)
  static const double screenH = 20;

  /// Top inset below the status bar
  static const double screenTop = 62;

  /// Bottom inset clearing the floating nav bar
  static const double screenBottom = 130;

  /// Card inner padding (20–22px in design)
  static const double cardPadding = 20;

  /// Gap between grid widgets / media cards (13–14px)
  static const double gridGap = 14;

  /// Gap between stacked list cards (11–13px)
  static const double listGap = 12;

  /// Gap between stacked CTA buttons
  static const double ctaGap = 11;

  // ───────────────────────── Component sizes ─────────────────────
  /// Glass icon button (44 × 44, the minimum tap target)
  static const double iconButton = 44;

  /// Avatar on Home (48), Profile (74)
  static const double avatar = 48;
  static const double avatarLg = 74;

  /// Signature park orb diameter
  static const double orb = 168;

  /// Floating bottom-nav height + side/bottom margin
  static const double navHeight = 74;
  static const double navMargin = 14;

  /// Button vertical padding (17px in design)
  static const double buttonV = 17;
  static const double buttonH = 22;

  // ───────────────────────── Presets ─────────────────────────────
  static const EdgeInsets screen = EdgeInsets.fromLTRB(
    screenH,
    screenTop,
    screenH,
    screenBottom,
  );

  static const EdgeInsets card = EdgeInsets.all(cardPadding);

  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    vertical: buttonV,
    horizontal: buttonH,
  );

  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    vertical: 7,
    horizontal: 14,
  );

  static const EdgeInsets fieldPadding = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 16,
  );
}
