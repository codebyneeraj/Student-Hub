import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary
  static const primary = Color(0xFF451EBB);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF5D3FD3);
  static const onPrimaryContainer = Color(0xFFD8CEFF);
  static const primaryFixed = Color(0xFFE6DEFF);
  static const primaryFixedDim = Color(0xFFCABEFF);
  static const onPrimaryFixed = Color(0xFF1C0062);
  static const onPrimaryFixedVariant = Color(0xFF4723BE);
  static const inversePrimary = Color(0xFFCABEFF);
  static const surfaceTint = Color(0xFF6042D6);

  // Secondary
  static const secondary = Color(0xFF5F5E5E);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFE5E2E1);
  static const onSecondaryContainer = Color(0xFF656464);
  static const secondaryFixed = Color(0xFFE5E2E1);
  static const secondaryFixedDim = Color(0xFFC8C6C5);
  static const onSecondaryFixed = Color(0xFF1C1B1B);
  static const onSecondaryFixedVariant = Color(0xFF474646);

  // Tertiary
  static const tertiary = Color(0xFF434449);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF5A5C60);
  static const onTertiaryContainer = Color(0xFFD4D4D9);
  static const tertiaryFixed = Color(0xFFE2E2E7);
  static const tertiaryFixedDim = Color(0xFFC6C6CB);
  static const onTertiaryFixed = Color(0xFF1A1C1F);
  static const onTertiaryFixedVariant = Color(0xFF45474B);

  // Surface
  static const surface = Color(0xFFFBF8FF);
  static const surfaceDim = Color(0xFFDAD9E3);
  static const surfaceBright = Color(0xFFFBF8FF);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF4F2FD);
  static const surfaceContainer = Color(0xFFEEEDF7);
  static const surfaceContainerHigh = Color(0xFFE8E7F1);
  static const surfaceContainerHighest = Color(0xFFE3E1EC);
  static const onSurface = Color(0xFF1A1B22);
  static const onSurfaceVariant = Color(0xFF484554);
  static const surfaceVariant = Color(0xFFE3E1EC);
  static const inverseSurface = Color(0xFF2F3038);
  static const inverseOnSurface = Color(0xFFF1EFFA);

  // Outline
  static const outline = Color(0xFF797586);
  static const outlineVariant = Color(0xFFC9C4D7);

  // Error
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // Background
  static const background = Color(0xFFFBF8FF);
  static const onBackground = Color(0xFF1A1B22);

  // Semantic accents
  static const success = Color(0xFF008544);
}

class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      onTertiary: AppColors.onTertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: AppColors.onTertiaryContainer,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      inverseSurface: AppColors.inverseSurface,
      onInverseSurface: AppColors.inverseOnSurface,
      inversePrimary: AppColors.inversePrimary,
      surfaceTint: AppColors.surfaceTint,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: GoogleFonts.interTextTheme(),
    );
  }
}
