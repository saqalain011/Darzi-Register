import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/login_screen.dart';
import 'package:darzi_register/screens/shop_setup_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, Locale locale, ThemeData theme) {
  return MaterialApp(
    theme: theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: home,
  );
}

Future<void> _pumpAt(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  tester.view.platformDispatcher.textScaleFactorTestValue = 1.4;
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
    tester.view.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('login screen shows the logo, tagline and Google button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(const LoginScreen(), const Locale('en'), AppTheme.light),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Darzi Register'), findsOneWidget);
    expect(
      find.text('Measurements, orders and payments in one place.'),
      findsOneWidget,
    );
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Internet is needed only the first time.'), findsOneWidget);
  });

  testWidgets('login screen fits narrow and wide screens in both locales', (
    WidgetTester tester,
  ) async {
    for (final double width in <double>[320, 412]) {
      for (final Locale locale in <Locale>[
        const Locale('en'),
        const Locale('ur'),
      ]) {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          await _pumpAt(tester, Size(width, 800));
          await tester.pumpWidget(
            _app(const LoginScreen(), locale, theme),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  testWidgets('missing Firebase configuration shows a message, not a crash', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(const LoginScreen(), const Locale('en'), AppTheme.light),
    );
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(
      find.text('Google sign-in is not set up correctly. Please contact support.'),
      findsOneWidget,
    );
  });

  testWidgets('shop setup screen fits narrow screens in both locales', (
    WidgetTester tester,
  ) async {
    for (final Locale locale in <Locale>[
      const Locale('en'),
      const Locale('ur'),
    ]) {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light,
        AppTheme.dark,
      ]) {
        await _pumpAt(tester, const Size(320, 800));
        await tester.pumpWidget(
          _app(const ShopSetupScreen(), locale, theme),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });
}
