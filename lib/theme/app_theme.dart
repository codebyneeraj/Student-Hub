import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ---------------------------------------------------------------------------
// Extra semantic colors not covered by the standard ColorScheme.
// Accessed via Theme.of(context).extension<AppExtraColors>()!
// ---------------------------------------------------------------------------

class AppExtraColors extends ThemeExtension<AppExtraColors> {
  final Color primaryFixed;
  final Color primaryFixedDim;
  final Color onPrimaryFixed;
  final Color onPrimaryFixedVariant;
  final Color secondaryFixed;
  final Color secondaryFixedDim;
  final Color onSecondaryFixed;
  final Color onSecondaryFixedVariant;
  final Color tertiaryFixed;
  final Color tertiaryFixedDim;
  final Color onTertiaryFixed;
  final Color onTertiaryFixedVariant;
  final Color success;
  final Color surfaceVariant;

  const AppExtraColors({
    required this.primaryFixed,
    required this.primaryFixedDim,
    required this.onPrimaryFixed,
    required this.onPrimaryFixedVariant,
    required this.secondaryFixed,
    required this.secondaryFixedDim,
    required this.onSecondaryFixed,
    required this.onSecondaryFixedVariant,
    required this.tertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiaryFixed,
    required this.onTertiaryFixedVariant,
    required this.success,
    required this.surfaceVariant,
  });

  @override
  AppExtraColors copyWith({
    Color? primaryFixed,
    Color? primaryFixedDim,
    Color? onPrimaryFixed,
    Color? onPrimaryFixedVariant,
    Color? secondaryFixed,
    Color? secondaryFixedDim,
    Color? onSecondaryFixed,
    Color? onSecondaryFixedVariant,
    Color? tertiaryFixed,
    Color? tertiaryFixedDim,
    Color? onTertiaryFixed,
    Color? onTertiaryFixedVariant,
    Color? success,
    Color? surfaceVariant,
  }) {
    return AppExtraColors(
      primaryFixed: primaryFixed ?? this.primaryFixed,
      primaryFixedDim: primaryFixedDim ?? this.primaryFixedDim,
      onPrimaryFixed: onPrimaryFixed ?? this.onPrimaryFixed,
      onPrimaryFixedVariant: onPrimaryFixedVariant ?? this.onPrimaryFixedVariant,
      secondaryFixed: secondaryFixed ?? this.secondaryFixed,
      secondaryFixedDim: secondaryFixedDim ?? this.secondaryFixedDim,
      onSecondaryFixed: onSecondaryFixed ?? this.onSecondaryFixed,
      onSecondaryFixedVariant: onSecondaryFixedVariant ?? this.onSecondaryFixedVariant,
      tertiaryFixed: tertiaryFixed ?? this.tertiaryFixed,
      tertiaryFixedDim: tertiaryFixedDim ?? this.tertiaryFixedDim,
      onTertiaryFixed: onTertiaryFixed ?? this.onTertiaryFixed,
      onTertiaryFixedVariant: onTertiaryFixedVariant ?? this.onTertiaryFixedVariant,
      success: success ?? this.success,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
    );
  }

  @override
  AppExtraColors lerp(ThemeExtension<AppExtraColors>? other, double t) {
    if (other is! AppExtraColors) return this;
    return AppExtraColors(
      primaryFixed: Color.lerp(primaryFixed, other.primaryFixed, t)!,
      primaryFixedDim: Color.lerp(primaryFixedDim, other.primaryFixedDim, t)!,
      onPrimaryFixed: Color.lerp(onPrimaryFixed, other.onPrimaryFixed, t)!,
      onPrimaryFixedVariant: Color.lerp(onPrimaryFixedVariant, other.onPrimaryFixedVariant, t)!,
      secondaryFixed: Color.lerp(secondaryFixed, other.secondaryFixed, t)!,
      secondaryFixedDim: Color.lerp(secondaryFixedDim, other.secondaryFixedDim, t)!,
      onSecondaryFixed: Color.lerp(onSecondaryFixed, other.onSecondaryFixed, t)!,
      onSecondaryFixedVariant: Color.lerp(onSecondaryFixedVariant, other.onSecondaryFixedVariant, t)!,
      tertiaryFixed: Color.lerp(tertiaryFixed, other.tertiaryFixed, t)!,
      tertiaryFixedDim: Color.lerp(tertiaryFixedDim, other.tertiaryFixedDim, t)!,
      onTertiaryFixed: Color.lerp(onTertiaryFixed, other.onTertiaryFixed, t)!,
      onTertiaryFixedVariant: Color.lerp(onTertiaryFixedVariant, other.onTertiaryFixedVariant, t)!,
      success: Color.lerp(success, other.success, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
    );
  }
}

// ---------------------------------------------------------------------------
// Light palette constants (kept for backward compatibility / reference).
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Builds both light and dark ThemeData.
// Cached as static final fields to prevent recalculation overhead.
// ---------------------------------------------------------------------------

class AppTheme {
  // ---- Light ----
  static const _lightExtra = AppExtraColors(
    primaryFixed: AppColors.primaryFixed,
    primaryFixedDim: AppColors.primaryFixedDim,
    onPrimaryFixed: AppColors.onPrimaryFixed,
    onPrimaryFixedVariant: AppColors.onPrimaryFixedVariant,
    secondaryFixed: AppColors.secondaryFixed,
    secondaryFixedDim: AppColors.secondaryFixedDim,
    onSecondaryFixed: AppColors.onSecondaryFixed,
    onSecondaryFixedVariant: AppColors.onSecondaryFixedVariant,
    tertiaryFixed: AppColors.tertiaryFixed,
    tertiaryFixedDim: AppColors.tertiaryFixedDim,
    onTertiaryFixed: AppColors.onTertiaryFixed,
    onTertiaryFixedVariant: AppColors.onTertiaryFixedVariant,
    success: AppColors.success,
    surfaceVariant: AppColors.surfaceVariant,
  );

  static final ThemeData light = _buildLightTheme();

  static ThemeData _buildLightTheme() {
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
      surfaceDim: AppColors.surfaceDim,
      surfaceBright: AppColors.surfaceBright,
      surfaceContainerLowest: AppColors.surfaceContainerLowest,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceContainerHigh,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: GoogleFonts.interTextTheme(),
      extensions: const [_lightExtra],
    );
  }

  // ---- Dark ----
  static const _darkExtra = AppExtraColors(
    primaryFixed: Color(0xFFE6DEFF),
    primaryFixedDim: Color(0xFFCABEFF),
    onPrimaryFixed: Color(0xFF1C0062),
    onPrimaryFixedVariant: Color(0xFFB49AFF),
    secondaryFixed: Color(0xFFE5E2E1),
    secondaryFixedDim: Color(0xFFC8C6C5),
    onSecondaryFixed: Color(0xFF1C1B1B),
    onSecondaryFixedVariant: Color(0xFFC8C6C5),
    tertiaryFixed: Color(0xFFE2E2E7),
    tertiaryFixedDim: Color(0xFFC6C6CB),
    onTertiaryFixed: Color(0xFF1A1C1F),
    onTertiaryFixedVariant: Color(0xFFC6C6CB),
    success: Color(0xFF6FDB9A),
    surfaceVariant: Color(0xFF484554),
  );

  static final ThemeData dark = _buildDarkTheme();

  static ThemeData _buildDarkTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFB49AFF),
      onPrimary: Color(0xFF1C0062),
      primaryContainer: Color(0xFF3A2196),
      onPrimaryContainer: Color(0xFFE6DEFF),
      secondary: Color(0xFFC8C6C5),
      onSecondary: Color(0xFF313030),
      secondaryContainer: Color(0xFF474646),
      onSecondaryContainer: Color(0xFFE5E2E1),
      tertiary: Color(0xFFC6C6CB),
      onTertiary: Color(0xFF2F3034),
      tertiaryContainer: Color(0xFF45474B),
      onTertiaryContainer: Color(0xFFE2E2E7),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF131218),
      onSurface: Color(0xFFE5E1EC),
      onSurfaceVariant: Color(0xFFC9C4D7),
      outline: Color(0xFF938FA0),
      outlineVariant: Color(0xFF484554),
      inverseSurface: Color(0xFFE5E1EC),
      onInverseSurface: Color(0xFF2F3038),
      inversePrimary: Color(0xFF6042D6),
      surfaceTint: Color(0xFFB49AFF),
      surfaceDim: Color(0xFF131218),
      surfaceBright: Color(0xFF39383F),
      surfaceContainerLowest: Color(0xFF0E0D13),
      surfaceContainerLow: Color(0xFF1B1A21),
      surfaceContainer: Color(0xFF201F27),
      surfaceContainerHigh: Color(0xFF2A292F),
      surfaceContainerHighest: Color(0xFF353439),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ),
      extensions: const [_darkExtra],
    );
  }
}
