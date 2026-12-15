import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wizard({
  required Locale locale,
  required ThemeData theme,
  Customer? customer,
}) {
  return MaterialApp(
    theme: theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: AddCustomerScreen(
      customer: customer,
      initialStep: customer == null ? 0 : 1,
      nextNumber: 1,
      usedNumbers: const <int, String>{},
    ),
  );
}

void main() {
  for (final Locale locale in <Locale>[
    const Locale('en'),
    const Locale('ur'),
  ]) {
    for (final ThemeData theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      testWidgets(
        'wizard buttons are centred and paired ${locale.languageCode} '
        '${theme.brightness.name}',
        (WidgetTester tester) async {
          addTearDown(() async {
            await tester.binding.setSurfaceSize(null);
          });
          await tester.binding.setSurfaceSize(const Size(360, 800));
          await tester.pumpWidget(_wizard(locale: locale, theme: theme));
          await tester.pumpAndSettle();

          Future<void> nextStep() async {
            final Finder next = find.byType(FilledButton).first;
            await tester.ensureVisible(next);
            await tester.pumpAndSettle();
            await tester.tap(next);
            await tester.pumpAndSettle();
          }

          Rect buttonRect(int index) => tester.getRect(
            find
                .byWidgetPredicate(
                  (Widget widget) => widget is SizedBox && widget.width == 130,
                )
                .at(index),
          );

          // Step 1: a single centred Next.
          final Rect single = buttonRect(0);
          expect((single.left + single.right) / 2, closeTo(180, 1));

          await tester.enterText(find.byType(TextFormField).first, 'Hanif');
          await tester.enterText(
            find.byType(TextFormField).at(1),
            '03001234567',
          );
          await nextStep();

          // Step 2: two equal-width buttons, 12dp apart, centred as a pair.
          final Rect previous = buttonRect(0);
          final Rect next = buttonRect(1);
          expect(previous.width, closeTo(next.width, 1));
          final double gap = (previous.left > next.right)
              ? previous.left - next.right
              : next.left - previous.right;
          expect(gap, closeTo(12, 1));
          expect((previous.left + next.right) / 2, closeTo(180, 2));
          if (Directionality.of(tester.element(find.byType(OutlinedButton))) ==
              TextDirection.rtl) {
            expect(previous.left, greaterThan(next.right));
          } else {
            expect(next.left, greaterThan(previous.right));
          }

          await nextStep();
          // Step 3: primary Save centred on top; Save without order below.
          final Rect save = buttonRect(0);
          expect((save.left + save.right) / 2, closeTo(180, 1));
          expect(tester.takeException(), isNull);

          // Edit mode still shows a centred two-button pair.
          await tester.pumpWidget(
            _wizard(
              locale: locale,
              theme: theme,
              customer: Customer(
                name: 'Hanif',
                phone: '03001234567',
                customerNo: 12,
                createdAt: DateTime(2025, 1, 1),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          final Rect back = buttonRect(0);
          final Rect editSave = buttonRect(1);
          expect(back.width, closeTo(editSave.width, 1));
          expect((back.left + editSave.right) / 2, closeTo(180, 2));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
