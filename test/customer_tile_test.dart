import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/customer_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Customer sample(
  int no, {
  required String name,
  String? phone,
  bool hasOrders = false,
  double due = 0,
}) {
  return Customer(
    id: no,
    customerNo: no,
    name: name,
    phone: phone,
    hasOrders: hasOrders,
    due: due,
    createdAt: DateTime(2025),
  );
}

Widget harness(Widget child, ThemeData theme, Locale locale) {
  return MaterialApp(
    theme: theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets(
    'CustomerTile renders all states across themes, locales and widths',
    (WidgetTester tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
        tester.view.platformDispatcher.clearTextScaleFactorTestValue();
      });

      for (final double width in <double>[320, 412]) {
        for (final Locale locale in <Locale>[
          const Locale('en'),
          const Locale('ur'),
        ]) {
          for (final ThemeData theme in <ThemeData>[
            AppTheme.light,
            AppTheme.dark,
          ]) {
            await tester.binding.setSurfaceSize(Size(width, 1600));
            tester.view.platformDispatcher.textScaleFactorTestValue = 1.4;
            await tester.pumpWidget(
              harness(
                Column(
                  children: <Widget>[
                    CustomerTile(
                      customer: sample(
                        12,
                        name: 'Hanif Ahmed',
                        phone: '0342-1234567',
                        hasOrders: true,
                        due: 4500,
                      ),
                      onTap: () {},
                    ),
                    CustomerTile(
                      customer: sample(13, name: 'Ali'),
                      onTap: () {},
                    ),
                    CustomerTile(
                      customer: sample(
                        14,
                        name: 'A very very long customer name',
                        phone: '03001234567',
                      ),
                      onTap: () {},
                      onLongPress: () {},
                    ),
                    CustomerTile(
                      customer: sample(
                        15,
                        name: 'Paid',
                        hasOrders: true,
                        due: 0,
                      ),
                      onTap: () {},
                    ),
                    CustomerTile(
                      customer: sample(16, name: 'احمد علی', due: 1200),
                      onTap: () {},
                    ),
                  ],
                ),
                theme,
                locale,
              ),
            );
            await tester.pumpAndSettle();

            expect(find.byType(CustomerTile), findsNWidgets(5));
            expect(tester.takeException(), isNull);
          }
        }
      }
    },
  );

  testWidgets('shows number, phone and due in English', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(
        CustomerTile(
          customer: sample(
            12,
            name: 'Hanif',
            phone: '0342-1234567',
            hasOrders: true,
            due: 4500,
          ),
          onTap: () {},
        ),
        AppTheme.light,
        const Locale('en'),
      ),
    );

    expect(find.text('#12'), findsOneWidget);
    expect(find.text('0342-1234567'), findsOneWidget);
    expect(find.text('Rs 4,500'), findsOneWidget);
    expect(find.text('due'), findsOneWidget);
  });

  testWidgets('shows No phone when phone is absent', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(
        CustomerTile(
          customer: sample(7, name: 'Ali'),
          onTap: () {},
        ),
        AppTheme.light,
        const Locale('en'),
      ),
    );

    expect(find.text('No phone'), findsOneWidget);
    expect(find.textContaining('Rs '), findsNothing);
  });
}
