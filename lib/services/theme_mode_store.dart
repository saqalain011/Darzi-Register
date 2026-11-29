import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved ThemeMode choice. System is the default.
class ThemeModeController {
  ThemeModeController._();

  static const String _key = 'app_theme_mode';
  static final ValueNotifier<ThemeMode> notifier = ValueNotifier<ThemeMode>(
    ThemeMode.system,
  );

  static Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    notifier.value = switch (prefs.getString(_key)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Future<void> set(ThemeMode mode) async {
    notifier.value = mode;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }
}
