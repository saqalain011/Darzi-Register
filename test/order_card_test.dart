import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Order sampleOrder(
  int id, {
  String status = OrderStatus.pending,
  double price = 1000,
  double paid = 0,
  DateTime? deliveryDate,
  String name = 'Hanif',
}) {
  return Order(
    id: id,
    customerId: id,
    customerName: name,
    customerPhone: '0342-1234567',
    garmentType: GarmentType.shalwarKameez,
    quantity: 2,
    price: price,
    paidAmount: paid,
    deliveryDate: deliveryDate ?? DateTime(2026, 12, 1),
    status: status,
    createdAt: DateTime(2026, 11, 1),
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
  final DateTime now = DateTime(2026, 12, 1);

  testWidgets(
    'OrderCard renders all states in both themes, locales and widths',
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
            await tester.binding.setSurfaceSize(Size(width, 1800));
            tester.view.platformDispatcher.textScaleFactorTestValue = 1.4;
            await tester.pumpWidget(
              harness(
                Column(
                  children: <Widget>[
                    OrderCard(
                      order: sampleOrder(
                        1,
                        deliveryDate: now.subtract(const Duration(days: 2)),
                      ),
                      now: now,
                      onTap: () {},
                    ),
                    OrderCard(
                      order: sampleOrder(2, paid: 1000),
                      now: now,
                      onTap: () {},
                    ),
                    OrderCard(
                      order: sampleOrder(3, paid: 400),
                      now: now,
                      onTap: () {},
                    ),
                    OrderCard(
                      order: sampleOrder(4, price: 0),
                      now: now,
                      onTap: () {},
                    ),
                    OrderCard(
                      order: sampleOrder(
                        5,
                        status: OrderStatus.delivered,
                        deliveryDate: now.subtract(const Duration(days: 1)),
                      ),
                      now: now,
                      onTap: () {},
                    ),
                    OrderCard(
                      order: sampleOrder(6),
                      now: now,
                      onTap: () {},
                      showCustomer: false,
                    ),
                  ],
                ),
                theme,
                locale,
              ),
            );
            await tester.pumpAndSettle();

            expect(find.byType(OrderCard), findsNWidgets(6));
            expect(tester.takeException(), isNull);
          }
        }
      }
    },
  );

  testWidgets('status pill tap is routed to onStatusTap', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      harness(
        OrderCard(
          order: sampleOrder(7),
          now: now,
          onTap: () {},
          onStatusTap: () => taps++,
        ),
        AppTheme.light,
        const Locale('en'),
      ),
    );

    await tester.tap(find.text('Pending'));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('paid and due amounts use Western digits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Column(
          children: <Widget>[
            OrderCard(order: sampleOrder(3, paid: 400), now: now, onTap: () {}),
            OrderCard(
              order: sampleOrder(2, paid: 1000),
              now: now,
              onTap: () {},
            ),
          ],
        ),
        AppTheme.light,
        const Locale('ur'),
      ),
    );

    expect(find.text('Rs 600 بقایا'), findsOneWidget);
    expect(find.text('ادا شدہ'), findsOneWidget);
  });
}
