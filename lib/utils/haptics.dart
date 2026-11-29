import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central haptic feedback helper.
///
/// All methods are no-ops while the user has "Vibration feedback" turned off.
class Haptics {
  const Haptics._();

  static const String _settingKey = 'settings.vibrationFeedback';

  static bool _enabled = true;

  static bool get enabled => _enabled;

  /// Loads the persisted setting at app start. Missing value means ON.
  static Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_settingKey) ?? true;
  }

  static Future<void> setEnabled(bool value) async {
    _enabled = value;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_settingKey, value);
  }

  static void _run(Future<void> Function() feedback) {
    if (!_enabled) return;
    // Some desktop/web platforms have no haptic channel; ignore that silently.
    feedback().catchError((Object error) {});
  }

  static void selection() => _run(HapticFeedback.selectionClick);

  static void light() => _run(HapticFeedback.lightImpact);

  static void success() => _run(HapticFeedback.mediumImpact);

  static void error() => _run(HapticFeedback.heavyImpact);
}
