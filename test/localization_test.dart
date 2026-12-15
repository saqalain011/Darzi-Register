import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Urdu uses an RTL layout in dark mode', (
    WidgetTester tester,
  ) async {
    // Pretend the system language is Urdu and the system theme is dark.
    tester.platformDispatcher.localesTestValue = <Locale>[const Locale('ur')];
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        locale: const Locale('ur'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(MainShell));
    expect(Localizations.localeOf(context), const Locale('ur'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).brightness, Brightness.dark);
    // The Customers placeholder is shown in Urdu.
    expect(find.text('گاہک'), findsOneWidget);
  });
}
