import 'package:flutter/material.dart';

import 'l10n/generated/app_localizations.dart';
import 'screens/main_shell.dart';
import 'services/locale_store.dart';
import 'theme.dart';
import 'utils/haptics.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocale.load();
  await Haptics.load();
  runApp(const DarziRegisterApp());
}

/// Root widget of Darzi Register.
class DarziRegisterApp extends StatelessWidget {
  const DarziRegisterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: AppLocale.notifier,
      builder: (BuildContext context, Locale? locale, Widget? child) {
        return MaterialApp(
          // The window title is localized as well.
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainShell(),
        );
      },
    );
  }
}
