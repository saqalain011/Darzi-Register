import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved language choice. A null locale means "follow the system".
class AppLocale {
  AppLocale._();

  static const String _key = 'app_locale';
  static final ValueNotifier<Locale?> notifier = ValueNotifier<Locale?>(null);

  static Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? code = prefs.getString(_key);
    notifier.value = switch (code) {
      'en' => const Locale('en'),
      'ur' => const Locale('ur'),
      _ => null,
    };
  }

  static Future<void> set(Locale locale) async {
    notifier.value = locale;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}

/// Small controller facade used by the Settings screen and by [main].
class LocaleController {
  const LocaleController._();

  static ValueNotifier<Locale?> get notifier => AppLocale.notifier;
  static Future<void> load() => AppLocale.load();
  static Future<void> set(Locale locale) => AppLocale.set(locale);
}
