import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/payment.dart';
import 'package:darzi_register/screens/receive_payment_sheet.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(
  List<Order> orders,
  List<Customer> customers,
  Future<bool> Function(Payment payment) onSave,
) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.light,
    home: Scaffold(
      body: Builder(
        builder: (BuildContext context) => ElevatedButton(
          onPressed: () async {
            await showModalBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              builder: (_) => ReceivePaymentSheet(
                orders: orders,
                customers: customers,
                savePayment: onSave,
              ),
            );
          },
          child: const Text('open sheet'),
        ),
      ),
    ),
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 1);
  final List<Customer> customers = <Customer>[
    Customer(id: 1, name: 'No Dues', createdAt: now),
    Customer(id: 2, name: 'Hanif', createdAt: now, phone: '03001234567'),
  ];
  final List<Order> orders = <Order>[
    Order(
      id: 1,
      customerId: 1,
      garmentType: GarmentType.shalwarKameez,
      price: 500,
      paidAmount: 500,
      deliveryDate: now,
      createdAt: now,
      customerName: 'No Dues',
    ),
    Order(
      id: 2,
      customerId: 2,
      garmentType: GarmentType.waistcoat,
      price: 1000,
      paidAmount: 250,
      deliveryDate: now,
      createdAt: now,
      customerName: 'Hanif',
    ),
  ];

  testWidgets(
    'lists customers with dues first and saves through the shared sheet',
    (WidgetTester tester) async {
      final List<Payment> saved = <Payment>[];
      await tester.pumpWidget(
        _host(orders, customers, (Payment payment) async {
          saved.add(payment);
          return true;
        }),
      );
      await tester.tap(find.text('open sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Receive payment'), findsOneWidget);
      final Rect hanif = tester.getRect(find.text('Hanif'));
      final Rect noDues = tester.getRect(find.text('No Dues'));
      expect(hanif.top, lessThan(noDues.top));

      await tester.tap(find.text('Hanif'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(OrderCard));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '100');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(saved, hasLength(1));
      expect(saved.single.amount, 100);
      expect(saved.single.orderId, 2);
      expect(find.text('Receive payment'), findsNothing);
    },
  );

  testWidgets('shows no pending balance when nothing is unpaid', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(orders, customers, (Payment payment) async => true),
    );
    await tester.tap(find.text('open sheet'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('No Dues'));
    await tester.pumpAndSettle();
    expect(find.text('No pending balance'), findsOneWidget);
  });
}
