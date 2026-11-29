import 'package:flutter/material.dart';

import 'l10n/generated/app_localizations.dart';
import 'screens/main_shell.dart';
import 'services/locale_store.dart';
import 'services/shop_profile.dart';
import 'services/theme_mode_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load both choices before runApp so the first frame uses the saved values.
  await LocaleController.load();
  await ThemeModeController.load();
  await ShopProfileStore.instance.load();
  runApp(const DarziRegisterApp());
}

/// Root widget of Darzi Register.
class DarziRegisterApp extends StatelessWidget {
  const DarziRegisterApp({super.key});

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
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const MainShell(),
            );
          },
        );
      },
    );
  }
}
