import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/features/orders/orders_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/order_status_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<int> seedOrder(WidgetTester tester) async {
  final int? id = await tester.runAsync(() async {
    final dynamic db = await DatabaseHelper.instance.database;
    await db.delete('payments');
    await db.delete('orders');
    await db.delete('customers');
    final int customerId = await DatabaseHelper.instance.insertCustomer(
      Customer(name: 'Hanif', createdAt: DateTime(2025)),
    );
    return DatabaseHelper.instance.insertOrder(
      Order(
        customerId: customerId,
        garmentType: GarmentType.shalwarKameez,
        quantity: 1,
        price: 1000,
        deliveryDate: DateTime(2026, 12, 1),
        createdAt: DateTime(2025),
      ),
    );
  });
  return id!;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.databaseNameOverride = 'orders_delivery_test.db';
  });

  testWidgets('receive and deliver writes payment and status together', (
    WidgetTester tester,
  ) async {
    final int id = await seedOrder(tester);
    final Order order = (await tester.runAsync<Order?>(
      () => DatabaseHelper.instance.getOrderById(id),
    ))!;

    await tester.runAsync(() async {
      await OrdersRepository().receivePaymentAndDeliver(
        order,
        order.balance,
        DateTime(2026, 12, 1),
        'Paid at delivery',
      );
    });

    final Order? updated = await tester.runAsync<Order?>(
      () => DatabaseHelper.instance.getOrderById(id),
    );
    expect(updated?.status, OrderStatus.delivered);
    expect(updated?.paidAmount, 1000);

    final List<Map<String, Object?>> payments = (await tester
        .runAsync<List<Map<String, Object?>>>(
          () async => (await DatabaseHelper.instance.database).query(
            'payments',
            where: 'order_id = ?',
            whereArgs: <Object?>[id],
          ),
        ))!;
    expect(payments, hasLength(1));
    expect((payments.first['amount'] as num).toDouble(), 1000);
    expect(payments.first['note'], 'Paid at delivery');
  });

  testWidgets('deliver only writes the status and no payment', (
    WidgetTester tester,
  ) async {
    final int id = await seedOrder(tester);
    final Order order = (await tester.runAsync<Order?>(
      () => DatabaseHelper.instance.getOrderById(id),
    ))!;

    await tester.runAsync(
      () => OrdersRepository().setStatus(order, OrderStatus.delivered),
    );

    final Order? updated = await tester.runAsync<Order?>(
      () => DatabaseHelper.instance.getOrderById(id),
    );
    expect(updated?.status, OrderStatus.delivered);
    expect(updated?.paidAmount, 0);
    final List<Map<String, Object?>> payments = (await tester
        .runAsync<List<Map<String, Object?>>>(
          () async => (await DatabaseHelper.instance.database).query(
            'payments',
            where: 'order_id = ?',
            whereArgs: <Object?>[id],
          ),
        ))!;
    expect(payments, isEmpty);
  });

  testWidgets('delivery sheet returns the chosen action', (
    WidgetTester tester,
  ) async {
    DeliveryAction? chosen;
    final Order order = Order(
      id: 9,
      customerId: 1,
      customerName: 'Hanif',
      customerPhone: '0342-1234567',
      garmentType: GarmentType.shalwarKameez,
      quantity: 2,
      price: 1000,
      paidAmount: 400,
      deliveryDate: DateTime(2026, 12, 1),
      createdAt: DateTime(2025),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () async {
                chosen = await showDeliverySheet(
                  context: context,
                  order: order,
                  onConfirm: (DeliveryAction action) async {
                    chosen = action;
                    return true;
                  },
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Receive payment and deliver'));
    await tester.pumpAndSettle();

    expect(chosen, DeliveryAction.receiveAndDeliver);
  });
}
