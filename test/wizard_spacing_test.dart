import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final Locale locale in <Locale>[
    const Locale('en'),
    const Locale('ur'),
  ]) {
    for (final ThemeData theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      testWidgets('wizard content starts 24dp below the step header '
          '${locale.languageCode} ${theme.brightness.name}', (
        WidgetTester tester,
      ) async {
        addTearDown(() async {
          await tester.binding.setSurfaceSize(null);
        });
        await tester.binding.setSurfaceSize(const Size(360, 800));
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            home: const AddCustomerScreen(
              nextNumber: 1,
              usedNumbers: <int, String>{},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(AddCustomerScreen)),
        );

        Future<double> gapBelowHeader(String contentText) async {
          final Rect header = tester.getRect(
            find.byKey(const ValueKey<String>('wizard_step_header')),
          );
          final Finder contentFinder = find.text(contentText).first;
          final Rect content = tester.getRect(contentFinder);
          return content.top - header.bottom;
        }

        expect(
          await gapBelowHeader(l10n.customerDetailsTitle),
          greaterThanOrEqualTo(24),
        );

        await tester.enterText(find.byType(TextFormField).first, 'Hanif');
        await tester.enterText(find.byType(TextFormField).at(1), '03001234567');
        await tester.tap(find.byType(FilledButton).first);
        await tester.pumpAndSettle();
        expect(
          await gapBelowHeader(l10n.measurementDateLabel),
          greaterThanOrEqualTo(24),
        );

        final Finder nextButton = find.byType(FilledButton).first;
        await tester.ensureVisible(nextButton);
        await tester.pumpAndSettle();
        await tester.tap(nextButton);
        await tester.pumpAndSettle();
        expect(
          await gapBelowHeader(l10n.orderDetailsTitle),
          greaterThanOrEqualTo(24),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
