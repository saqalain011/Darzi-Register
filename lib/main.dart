import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db/database_helper.dart';
import 'l10n/generated/app_localizations.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/backup_service.dart';
import 'services/locale_store.dart';
import 'services/order_photo_service.dart';
import 'services/shop_profile.dart';
import 'services/startup_cache.dart';
import 'services/theme_mode_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep the native splash until the Flutter splash paints its first frame.
  FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);
  // Load local choices before runApp so dark mode never flashes white.
  await SharedPreferences.getInstance();
  await DatabaseHelper.instance.database;
  // Firebase reads the bundled google-services.json; a missing config is
  // reported on the login screen instead of crashing the app.
  await AuthService.instance.initialize();
  // Local writes are the source of truth; the backup only observes them.
  DatabaseHelper.onLocalWrite = () {
    BackupService.instance.notifyChange();
  };
  await BackupService.instance.start();
  // Signing out stops the background backup. Signing in starts it again from
  // the login screen, after the account/restore choice is settled, so a pending
  // backup never races with an account wipe or a restore.
  AuthService.instance.authStateChanges.listen((User? user) {
    if (user != null) return;
    unawaited(BackupService.instance.stop());
  });
  // Never awaited: stale photo files are removed while the splash animates.
  OrderPhotoService.instance.cleanupAtStartup().catchError((Object error) {
    debugPrint('Order photo cleanup failed: $error');
  });
  await LocaleController.load();
  await ThemeModeController.load();
  await ShopProfileStore.instance.load();

  // Preload during the splash, capped so a slow DB cannot hold the UI forever.
  // A failure is logged and never blocks the first screen.
  final Future<void> preload = StartupCache.preload()
      .timeout(const Duration(seconds: 2, milliseconds: 500), onTimeout: () {})
      .catchError((Object error) {
        debugPrint('Startup preload failed: $error');
      });
  runApp(DarziRegisterApp(preload: preload));
}

/// Root widget of Darzi Register.
class DarziRegisterApp extends StatelessWidget {
  const DarziRegisterApp({super.key, required this.preload});

  final Future<void> preload;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: LocaleController.notifier,
      builder: (BuildContext context, Locale? locale, Widget? child) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeModeController.notifier,
          builder: (BuildContext context, ThemeMode mode, Widget? child) {
            return MaterialApp(
              onGenerateTitle: (BuildContext context) =>
                  AppLocalizations.of(context).appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              themeAnimationDuration: Duration.zero,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: StartupRouter(preload: preload),
              // Respect the system font scale but never beyond 1.3x.
              builder: (BuildContext context, Widget? app) {
                final MediaQueryData media = MediaQuery.of(context);
                final double scale = media.textScaler.scale(1).clamp(1.0, 1.3);
                return MediaQuery(
                  data: media.copyWith(textScaler: TextScaler.linear(scale)),
                  child: app ?? const SizedBox.shrink(),
                );
              },
            );
          },
        );
      },
    );
  }
}
