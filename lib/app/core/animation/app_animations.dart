import 'package:flutter/animation.dart';

/// ParkMate motion system — single source of truth for curves and
/// durations.
///
/// The design's personality lives in two curves:
///  * [spring] — playful overshoot for anything the user touches
///  * [ease]   — confident glide for everything that moves on its own
///
/// Durations split into two tiers:
///  * **Interaction** (fast, user-triggered): presses, sheets, toasts.
///  * **Ambient** (slow loops that make the UI feel alive): blobs,
///    radar rings, orb float, sheen.
///
/// Policy: ambient motion belongs to backgrounds and signature
/// elements only; controls animate exclusively on interaction. Honour
/// `MediaQuery.disableAnimations` for ambient loops (reduced motion).
abstract final class AppAnimations {
  // ═══════════════════════════ Curves ════════════════════════════

  /// --spring: cubic-bezier(.34, 1.56, .64, 1) — overshoot on press.
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1.0);

  /// --ease: cubic-bezier(.22, 1, .36, 1) — autonomous glide.
  static const Curve ease = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Confetti deceleration: cubic-bezier(.16, .8, .4, 1).
  static const Curve confetti = Cubic(0.16, 0.8, 0.4, 1.0);

  /// Ambient loops breathe symmetrically.
  static const Curve ambient = Curves.easeInOut;

  // ════════════════════════ Interaction ══════════════════════════

  /// Hairline state changes (color, border).
  static const Duration xFast = Duration(milliseconds: 150);

  /// Chips, toggles, row presses (~.3s).
  static const Duration fast = Duration(milliseconds: 300);

  /// Buttons, icon scale (~.35s).
  static const Duration press = Duration(milliseconds: 350);

  /// View fade-in, overlays (~.45s).
  static const Duration medium = Duration(milliseconds: 450);

  /// View slide+scale page transition (~.55s).
  static const Duration pageTransition = Duration(milliseconds: 550);

  /// Modal sheet spring-up (~.6s).
  static const Duration sheet = Duration(milliseconds: 600);

  /// Toast spring in/out (~.5s).
  static const Duration toast = Duration(milliseconds: 500);

  /// Detect banner spring-down (~.65s).
  static const Duration banner = Duration(milliseconds: 650);

  /// Orb save squash-and-pop + ripple.
  static const Duration orbSave = Duration(milliseconds: 900);

  /// Confetti particle flight.
  static const Duration confettiFlight = Duration(milliseconds: 900);

  /// Save-screen check draw (ring, then mark after a delay).
  static const Duration checkRing = Duration(milliseconds: 1000);
  static const Duration checkMark = Duration(milliseconds: 550);
  static const Duration checkMarkDelay = Duration(milliseconds: 850);

  // ═══════════════════════════ Ambient ═══════════════════════════

  /// Status-dot pulse.
  static const Duration dotPulse = Duration(milliseconds: 2200);

  /// Radar rings around the orb.
  static const Duration radar = Duration(milliseconds: 3200);

  /// Glow breathing (car glow, success halo).
  static const Duration glowPulse = Duration(seconds: 4);

  /// Orb idle float.
  static const Duration orbFloat = Duration(milliseconds: 5400);

  /// Empty-state illustration float.
  static const Duration floaty = Duration(seconds: 5);

  /// Light sheen sweep across the screen.
  static const Duration sheen = Duration(seconds: 9);

  /// Background blob drifts (staggered 16–24s).
  static const Duration blobDrift1 = Duration(seconds: 16);
  static const Duration blobDrift2 = Duration(seconds: 21);
  static const Duration blobDrift3 = Duration(seconds: 19);
  static const Duration blobDrift4 = Duration(seconds: 24);

  // ═══════════════════════════ Timing ════════════════════════════

  /// How long a toast stays visible before auto-dismiss.
  static const Duration toastHold = Duration(milliseconds: 2400);
}
