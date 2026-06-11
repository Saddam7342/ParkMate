import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

export 'app_colors.dart';
export 'app_glass.dart';
export 'app_gradients.dart';
export 'app_radius.dart';
export 'app_shadows.dart';
export 'app_spacing.dart';
export 'app_text_styles.dart';

/// ParkMate theme — maps the design tokens onto Material so that
/// framework widgets (inputs, dialogs, ripples, selection) pick up
/// the design system automatically. Custom glass components read
/// tokens directly.
///
/// The product is dark-only by design; [dark] is the app theme.
abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg0,
      canvasColor: AppColors.bg0,
      splashFactory: NoSplash.splashFactory, // design uses scale, not ripple
      highlightColor: AppColors.pressedWash,
      dividerColor: AppColors.divider,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.onAccent,
        secondary: AppColors.cyan,
        onSecondary: AppColors.bg0,
        tertiary: AppColors.violet,
        surface: AppColors.bg1,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.stroke,
        outlineVariant: AppColors.divider,
        error: AppColors.danger,
        onError: AppColors.onAccent,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.display,
        headlineLarge: AppTextStyles.h1,
        headlineMedium: AppTextStyles.h2,
        headlineSmall: AppTextStyles.h3,
        titleLarge: AppTextStyles.h4,
        titleMedium: AppTextStyles.titleLg,
        titleSmall: AppTextStyles.titleMd,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.bodySm,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
        labelMedium: AppTextStyles.eyebrow,
        labelSmall: AppTextStyles.micro,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.selection,
        selectionHandleColor: AppColors.accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pressedWash,
        contentPadding: AppSpacing.fieldPadding,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.rSm,
          borderSide: BorderSide(color: AppColors.stroke),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.rSm,
          borderSide: BorderSide(color: AppColors.accentStroke, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.rSm,
          borderSide: BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.rSm,
          borderSide: BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent, // sheets are custom glass
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Color(0x8C050812),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.transparent, // dialogs are custom glass
        surfaceTintColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.transparent
              : AppColors.stroke,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.accentDeep
              : AppColors.glass2,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
    );
  }
}
