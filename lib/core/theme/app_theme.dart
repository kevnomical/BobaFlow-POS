import 'package:flutter/material.dart';

import 'boba_colors.dart';

/// Kitchen-first UI: dark mode only, high contrast, large tap targets (see [KitchenMetrics]).
abstract final class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      visualDensity: VisualDensity.standard,
      applyElevationOverlayColor: true,
    );

    final colorScheme = ColorScheme.dark(
      surface: BobaColors.teaSurface,
      onSurface: BobaColors.pearlHighlight,
      primary: BobaColors.brownSugar,
      onPrimary: BobaColors.teaBlack,
      secondary: BobaColors.caramel,
      onSecondary: BobaColors.teaBlack,
      tertiary: BobaColors.matchaAccent,
      onTertiary: BobaColors.teaBlack,
      error: BobaColors.strawberryAlert,
      onError: BobaColors.pearlHighlight,
      surfaceContainerHighest: BobaColors.teaSurfaceVariant,
      outline: BobaColors.outlineMuted,
      outlineVariant: BobaColors.outlineMuted.withValues(alpha: 0.5),
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BobaColors.teaBlack,
      canvasColor: BobaColors.teaBlack,
      dividerColor: BobaColors.outlineMuted.withValues(alpha: 0.35),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: BobaColors.teaSurface,
        foregroundColor: BobaColors.pearlHighlight,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: BobaColors.teaSurfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(KitchenMetrics.minTouch, KitchenMetrics.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(KitchenMetrics.minTouch, KitchenMetrics.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(KitchenMetrics.minTouch, KitchenMetrics.minTouch),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: BobaColors.milkFoam,
        textColor: BobaColors.pearlHighlight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: BobaColors.teaSurfaceVariant,
        contentTextStyle: const TextStyle(
          color: BobaColors.pearlHighlight,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: _textTheme(colorScheme),
    );
  }

  static TextTheme _textTheme(ColorScheme cs) {
    return TextTheme(
      headlineLarge: TextStyle(
        fontWeight: FontWeight.w700,
        color: cs.onSurface,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
      bodyLarge: TextStyle(
        color: cs.onSurface,
        height: 1.35,
      ),
      bodyMedium: TextStyle(
        color: BobaColors.onSurfaceMuted,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontWeight: FontWeight.w600,
        color: cs.primary,
        letterSpacing: 0.2,
      ),
    );
  }
}

/// Back-of-house ergonomics: 48×48 dp minimum touch targets (research baseline).
abstract final class KitchenMetrics {
  static const double minTouch = 48;
}
