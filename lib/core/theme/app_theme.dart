import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Palette tirée de l'icône : noir graphite légèrement bleuté, blancs froids.
abstract final class AppColors {
  static const background = Color(0xFF0B0B0E); // fond de l'icône, splash
  static const surfaceLowest = Color(0xFF070709);
  static const surfaceLow = Color(0xFF131318);
  static const surface = Color(0xFF18181E);
  static const surfaceHigh = Color(0xFF202028);
  static const surfaceHighest = Color(0xFF2A2A33);
  static const outline = Color(0xFF3A3A45);
  static const outlineVariant = Color(0xFF25252D);
  static const foreground = Color(0xFFF3F3F6); // blanc du « play »
  static const muted = Color(0xFF9A9CA8);
  static const accent = Color(0xFF747785); // gris acier des reflets
  static const error = Color(0xFFF2B8B5);
}

/// Thème unique, sombre, aligné sur l'identité de l'icône.
abstract final class AppTheme {
  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.foreground,
      onPrimary: AppColors.background,
      secondary: AppColors.accent,
      onSecondary: AppColors.foreground,
      error: AppColors.error,
      onError: AppColors.background,
      surface: AppColors.background,
      onSurface: AppColors.foreground,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.surfaceLowest,
      surfaceContainerLow: AppColors.surfaceLow,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          color: AppColors.foreground,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(color: AppColors.muted),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.surfaceHighest,
        side: BorderSide.none,
        labelStyle: const TextStyle(color: AppColors.foreground),
        iconTheme: const IconThemeData(color: AppColors.muted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceLow,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.foreground,
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.foreground),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.surfaceHighest,
        contentTextStyle: TextStyle(color: AppColors.foreground),
        actionTextColor: AppColors.foreground,
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.foreground,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.foreground,
        selectionColor: AppColors.surfaceHighest,
        selectionHandleColor: AppColors.foreground,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.outlineVariant),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.background,
        indicatorColor: AppColors.surfaceHighest,
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }
}
