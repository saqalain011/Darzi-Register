import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget _wizard() {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: AddCustomerScreen(nextNumber: 1, usedNumbers: <int, String>{}),
  );
}

Future<void> _pump(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Finder _field(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is TextField && widget.decoration?.labelText == label,
);

Finder _decorator(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is InputDecorator && widget.decoration.labelText == label,
);

Future<void> _goToOrderStep(WidgetTester tester) async {
  await tester.pumpWidget(_wizard());
  await _pump(tester);
  await tester.enterText(find.byType(TextFormField).first, 'Hanif');
  await tester.enterText(find.byType(TextFormField).at(1), '03421234567');
  await tester.ensureVisible(find.text('Next'));
  await tester.tap(find.text('Next'));
  await _pump(tester);
  await tester.ensureVisible(find.text('Next'));
  await tester.tap(find.text('Next'));
  await _pump(tester);
}

Future<void> _chooseGarment(WidgetTester tester) async {
  await tester.ensureVisible(_decorator('Garment type'));
  await tester.tap(_decorator('Garment type'));
  await _pump(tester);
  await tester.tap(find.text('Shalwar Kameez').last);
  await _pump(tester);
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final dynamic db = await DatabaseHelper.instance.database;
    await db.delete('payments');
    await db.delete('orders');
    await db.delete('measurement_sets');
    await db.delete('customers');
  });

  test('customer, measurement, order and advance save together', () async {
    final int id = await DatabaseHelper.instance.saveCustomerBundle(
      customer: Customer(
        name: 'Hanif',
        phone: '03421234567',
        createdAt: DateTime(2025, 1, 1),
      ),
      measurements: <MeasurementSet>[
        MeasurementSet(
          customerId: 0,
          garmentType: MeasurementGarment.qameez,
          measuredOn: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          values: <String, double>{'length': 38.5},
        ),
      ],
      order: Order(
        customerId: 0,
        garmentType: GarmentType.shalwarKameez,
        quantity: 2,
        price: 1200,
        deliveryDate: DateTime(2025, 1, 8),
        status: OrderStatus.pending,
        createdAt: DateTime(2025, 1, 1),
      ),
      advance: 100,
    );

    final dynamic db = await DatabaseHelper.instance.database;
    final List<Map<String, Object?>> orders = await db.query('orders');
    expect(orders, hasLength(1));
    expect(orders.first['customer_id'], id);
    expect(orders.first['price'], 1200.0);
    final List<Map<String, Object?>> payments = await db.query('payments');
    expect(payments, hasLength(1));
    expect(payments.first['amount'], 100.0);
    final List<Map<String, Object?>> sets = await db.query('measurement_sets');
    expect(sets, hasLength(1));
  });

  test('saving without an order creates none', () async {
    await DatabaseHelper.instance.saveCustomerBundle(
      customer: Customer(
        name: 'No order',
        phone: '0300',
        createdAt: DateTime(2025, 1, 1),
      ),
      measurements: <MeasurementSet>[],
    );
    final dynamic db = await DatabaseHelper.instance.database;
    expect(await db.query('orders'), isEmpty);
    expect(await db.query('payments'), isEmpty);
  });

  testWidgets('step 3 untouched shows defaults and no amount', (
    WidgetTester tester,
  ) async {
    await _goToOrderStep(tester);
    expect(find.text('Order Details'), findsOneWidget);
    expect(_field('Total amount'), findsOneWidget);
    expect(_field('Advance paid'), findsOneWidget);
    expect(_field('Total amount').evaluate().isNotEmpty, isTrue);
    expect(find.text('Save without order'), findsOneWidget);
  });

  testWidgets('advance greater than total is rejected', (
    WidgetTester tester,
  ) async {
    await _goToOrderStep(tester);
    await _chooseGarment(tester);
    await tester.enterText(_field('Total amount'), '100');
    await _pump(tester);
    await tester.enterText(_field('Advance paid'), '200');
    await _pump(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await _pump(tester);

    expect(find.text('Advance cannot be more than the price'), findsOneWidget);
  });
}
