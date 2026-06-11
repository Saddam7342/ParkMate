import 'package:flutter/material.dart';

import 'app_colors.dart';

/// ParkMate type scale — single source of truth.
///
/// The design uses the platform system font (SF Pro on iOS,
/// Roboto / Segoe UI Variable elsewhere), so [fontFamily] is null.
/// Weights skew heavy (w700–w800) with tight letter-spacing on
/// headings and wide uppercase tracking on labels.
///
/// Usage: `Text('…', style: AppTextStyles.h1)` or reach the same
/// styles through `Theme.of(context).textTheme`.
abstract final class AppTextStyles {
  static const String? fontFamily = null; // platform default

  // ───────────────────────── Display & headings ──────────────────
  /// 52px · distance readout on Find screen
  static const TextStyle display = TextStyle(
    fontSize: 52,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.6,
    height: 1.0,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 30px · screen header (shead h1)
  static const TextStyle h1 = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    height: 1.05,
    color: AppColors.textPrimary,
  );

  /// 27px · home greeting
  static const TextStyle greeting = TextStyle(
    fontSize: 27,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.7,
    color: AppColors.textPrimary,
  );

  /// 25px · hero titles, large widget numerals
  static const TextStyle h2 = TextStyle(
    fontSize: 25,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.1,
    color: AppColors.textPrimary,
  );

  /// 22px · dialog / profile titles
  static const TextStyle h3 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
  );

  /// 19–20px · card titles, sheet titles
  static const TextStyle h4 = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.35,
    color: AppColors.textPrimary,
  );

  // ───────────────────────── Titles & body ───────────────────────
  /// 16.5px · list item / vehicle titles
  static const TextStyle titleLg = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  /// 16px · button labels
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.onAccent,
  );

  /// 15px · emphasized inline values, input text
  static const TextStyle titleMd = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  /// 14.5px · primary body / row labels
  static const TextStyle body = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// 13.5px · secondary body, subtitles
  static const TextStyle bodySm = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  // ───────────────────────── Captions & labels ───────────────────
  /// 12.5px · chips, helper text
  static const TextStyle caption = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  /// 12px · timestamps, metadata
  static const TextStyle captionSm = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
  );

  /// 11.5px · uppercase eyebrow / section label
  static const TextStyle eyebrow = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.textTertiary,
  );

  /// 11.5px · uppercase status pill (Parked · Safe)
  static const TextStyle statusPill = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.8,
    color: AppColors.successLight,
  );

  /// 10.5px · micro labels (PHOTO tag, stat captions)
  static const TextStyle micro = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    color: AppColors.textTertiary,
  );

  /// 10px · bottom-nav labels
  static const TextStyle navLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.textTertiary,
  );

  /// Wrap any numeric style with tabular figures so timers /
  /// distances don't jitter as digits change width.
  static TextStyle numeric(TextStyle base) => base.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
