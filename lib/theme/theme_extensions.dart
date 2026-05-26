import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Convenience extensions so widgets can write `context.colors.primary`
/// instead of `Theme.of(context).colorScheme.primary`.
extension ThemeX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppExtraColors get extraColors => Theme.of(this).extension<AppExtraColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
