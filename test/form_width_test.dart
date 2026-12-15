import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/screens/shop_profile_screen.dart';
import 'package:darzi_register/services/shop_profile.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home, ThemeData theme, Locale locale) => MaterialApp(
  theme: theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  home: home,
);

Future<void> _pump(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _goToMeasurement(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'Hanif');
  await tester.enterText(find.byType(TextFormField).at(1), '03001234567');
  final Finder next = find.byType(FilledButton).first;
  await tester.ensureVisible(next);
  await tester.tap(next);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is TextField && widget.decoration?.labelText == label,
);

void main() {
  for (final double width in <double>[360, 800]) {
    for (final Locale locale in <Locale>[
      const Locale('en'),
      const Locale('ur'),
    ]) {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light,
        AppTheme.dark,
      ]) {
        testWidgets('forms fill the available width at ${width.toInt()}dp '
            '${locale.languageCode} ${theme.brightness.name}', (
          WidgetTester tester,
        ) async {
          addTearDown(() async {
            await tester.binding.setSurfaceSize(null);
          });
          await tester.binding.setSurfaceSize(Size(width, 800));

          await tester.pumpWidget(
            _app(
              const AddCustomerScreen(
                nextNumber: 1,
                usedNumbers: <int, String>{},
              ),
              theme,
              locale,
            ),
          );
          await _pump(tester);

          final AppLocalizations l10n = AppLocalizations.of(
            tester.element(find.byType(AddCustomerScreen)),
          );
          final Rect name = tester.getRect(_field(l10n.customerNameHint));
          final double left = width > 600 ? (width - 560) / 2 + 16 : 16;
          final double right = width > 600
              ? (width + 560) / 2 - 16
              : width - 16;
          expect(name.left, closeTo(left, 0.5));
          expect(name.right, closeTo(right, 0.5));

          await _goToMeasurement(tester);
          final Rect length = tester.getRect(
            find
                .byWidgetPredicate(
                  (Widget widget) =>
                      widget is InputDecorator &&
                      widget.decoration.labelText == l10n.measurementLength,
                )
                .first,
          );
          final Rect shoulder = tester.getRect(
            find.byWidgetPredicate(
              (Widget widget) =>
                  widget is InputDecorator &&
                  widget.decoration.labelText == l10n.measurementTeera,
            ),
          );
          expect(
            <double>[
              length.left,
              shoulder.left,
            ].reduce((a, b) => a < b ? a : b),
            closeTo(left, 0.5),
          );
          expect(
            <double>[
              length.right,
              shoulder.right,
            ].reduce((a, b) => a > b ? a : b),
            closeTo(right, 0.5),
          );

          await tester.pumpWidget(
            _app(
              ShopProfileScreen(store: const ShopProfileStore()),
              theme,
              locale,
            ),
          );
          await _pump(tester);
          final Rect shopName = tester.getRect(_field(l10n.shopNameHint));
          expect(shopName.left, closeTo(left, 0.5));
          expect(shopName.right, closeTo(right, 0.5));
        });
      }
    }
  }
}
