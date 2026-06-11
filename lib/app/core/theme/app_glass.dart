import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'app_colors.dart';
import 'app_gradients.dart';
import 'app_radius.dart';
import 'app_shadows.dart';

/// ParkMate glassmorphism / liquid-glass tokens — single source of
/// truth for translucent surfaces.
///
/// A liquid-glass surface in this design is the sum of four things:
///   1. a translucent white fill (8–16%) over the dark canvas,
///   2. a 1px white stroke (13–28%),
///   3. a backdrop blur (the "frosted" effect), and
///   4. a top-edge inner highlight + diagonal sheen that sell the
///      sense of a polished glass slab catching light.
///
/// This class provides the static pieces (blur sigmas, decorations,
/// the sheen gradient, the inner-highlight color). A `GlassCard` /
/// `GlassContainer` widget composes them with [blurFilter] inside a
/// `BackdropFilter` — Flutter can't express backdrop blur as a
/// `BoxDecoration` alone, so the blur stays a widget-level concern
/// while every visual constant lives here.
abstract final class AppGlass {
  // ───────────────────────── Blur sigmas ─────────────────────────
  /// --blur: saturate(160%) blur(34px) → heavy surfaces
  /// (cards, sheets, nav bar, dialogs).
  static const double blurHeavy = 34;

  /// blur(20–24px) → chips, buttons, search, light glass.
  static const double blurLight = 20;

  /// blur(8px) → veils dimming the screen behind a sheet/dialog.
  static const double blurVeil = 8;

  /// Backdrop saturation boost baked into the design's `--blur`.
  static const double saturation = 1.6;

  /// Ready-made `ImageFilter` for a `BackdropFilter` child.
  /// Pass [blurHeavy] / [blurLight] / [blurVeil].
  static ImageFilter blurFilter([double sigma = blurHeavy]) =>
      ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);

  // ───────────────────────── Edge lighting ───────────────────────
  /// Top inner highlight (CSS `inset 0 1px 0 rgba(255,255,255,.14)`).
  /// Flutter has no inset shadow — render as a 1px top border or a
  /// foreground gradient on the glass slab.
  static const Color innerHighlight = Color(0x24FFFFFF);

  /// Diagonal sheen overlaid on the slab (the `.card::before` wash).
  static const Gradient sheen = AppGradients.cardSheen;

  // ───────────────────────── Decorations ─────────────────────────
  /// Default glass card surface (`.card`): 8% fill, 13% stroke,
  /// large radius, soft shadow. Compose with [blurFilter] +
  /// [blurHeavy] for the frosted effect.
  static BoxDecoration surface({
    BorderRadius radius = AppRadius.rLg,
    Color fill = AppColors.glass,
    Color stroke = AppColors.stroke,
    List<BoxShadow> shadow = AppShadows.soft,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: radius,
      border: Border.all(color: stroke),
      boxShadow: shadow,
    );
  }

  /// Lighter glass for chips / inputs / icon buttons (`.chip`,
  /// `.iconbtn`): same recipe at smaller radius, no drop shadow.
  /// Compose with [blurLight].
  static BoxDecoration light({
    BorderRadius radius = AppRadius.rSm,
    Color fill = AppColors.glass,
    Color stroke = AppColors.stroke,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: radius,
      border: Border.all(color: stroke),
    );
  }

  /// Elevated floating chrome (`.bnav`, `.sheet`, `.toast`): opaque-ish
  /// tinted surface, brighter stroke, deep shadow. Compose with
  /// [blurHeavy].
  static BoxDecoration elevated({
    BorderRadius radius = AppRadius.rNav,
    Color fill = AppColors.navSurface,
    double fillOpacity = 0.72,
    Color stroke = AppColors.strokeHi,
    List<BoxShadow> shadow = AppShadows.deep,
  }) {
    return BoxDecoration(
      color: fill.withValues(alpha: fillOpacity),
      borderRadius: radius,
      border: Border.all(color: stroke),
      boxShadow: shadow,
    );
  }

  /// Full-screen dimming veil behind a sheet or dialog
  /// (`.sheet-veil` / `.overlay`). Wrap in a `BackdropFilter` with
  /// [blurVeil].
  static BoxDecoration veil({double opacity = 0.55}) {
    return BoxDecoration(
      color: const Color(0xFF050812).withValues(alpha: opacity),
    );
  }
}
