import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages the app's theme mode (light / dark / system) with persistence.
/// Optimized to cache the SharedPreferences instance and use synchronous,
/// fire-and-forget writes to eliminate platform channel event-loop latency.
class ThemeProvider extends ValueNotifier<ThemeMode> {
  static const _key = 'theme_mode';
  final SharedPreferences _prefs;

  ThemeProvider._(super.mode, this._prefs);

  /// Loads the saved preference and creates the provider.
  static Future<ThemeProvider> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return ThemeProvider._(mode, prefs);
  }

  ThemeMode get themeMode => value;

  /// Changes the theme mode instantly and writes to persistence asynchronously
  /// in a fire-and-forget manner to prevent UI blocking.
  void setThemeMode(ThemeMode mode) {
    if (value == mode) return;
    value = mode;
    _prefs.setString(_key, mode.name);
  }

  /// Toggles the theme between light and dark synchronously.
  void toggleTheme() {
    final next = value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setThemeMode(next);
  }

  /// Resolves whether the app is currently rendering in dark mode,
  /// accounting for ThemeMode.system by checking platform brightness.
  bool isDark(BuildContext context) {
    if (value == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
    return value == ThemeMode.dark;
  }
}
