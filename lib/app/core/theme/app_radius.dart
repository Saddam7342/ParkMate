import 'package:flutter/widgets.dart';

/// ParkMate corner-radius tokens — single source of truth.
///
/// Maps the design's --r-sm / --r-md / --r-lg plus the component
/// radii used throughout the prototype.
abstract final class AppRadius {
  // ───────────────────────── Scale ───────────────────────────────
  /// 13–14px · tiny accessories (row pins, option buttons)
  static const double xs = 14;

  /// --r-sm 18px · inputs, thumbnails, small tiles
  static const double sm = 18;

  /// --r-md 24px · widgets, inner cards, primary buttons
  static const double md = 24;

  /// --r-lg 28px · hero cards
  static const double lg = 28;

  /// 36px · modal sheets (34px overlay dialogs round to this)
  static const double xl = 36;

  /// 999px · pills, chips, toasts
  static const double full = 999;

  // ───────────────────────── Component ───────────────────────────
  /// Glass icon button (16px)
  static const double iconButton = 16;

  /// Avatar tile (18px at 48px size, 28px at 74px size)
  static const double avatar = 18;
  static const double avatarLg = 28;

  /// Floating bottom nav (30px)
  static const double nav = 30;

  // ───────────────────────── Presets ─────────────────────────────
  static const BorderRadius rXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius rFull = BorderRadius.all(Radius.circular(full));
  static const BorderRadius rNav = BorderRadius.all(Radius.circular(nav));
  static const BorderRadius rIconButton =
      BorderRadius.all(Radius.circular(iconButton));
}
