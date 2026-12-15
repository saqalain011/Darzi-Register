import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/features/orders/order_totals.dart';
import 'package:darzi_register/features/orders/orders_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/payment.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:darzi_register/screens/customer_detail_screen.dart';
import 'package:darzi_register/screens/order_detail_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _dbName = 'order_payment_flows_test.db';

Future<Database> _freshDb() async {
  await DatabaseHelper.instance.resetForTests();
  DatabaseHelper.databaseNameOverride = _dbName;
  await deleteDatabase(p.join(await getDatabasesPath(), _dbName));
  return DatabaseHelper.instance.database;
}

Future<Order> _orderWithAdvance() async {
  final int id = await DatabaseHelper.instance.saveCustomerBundle(
    customer: Customer(
      customerNo: 12,
      name: 'Hanif',
      phone: '03001234567',
      createdAt: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 2),
    ),
    measurements: const <MeasurementSet>[],
    order: Order(
      customerId: 0,
      garmentType: GarmentType.shalwarKameez,
      quantity: 2,
      price: 10000,
      notes: 'Two suits',
      deliveryDate: DateTime(2025, 2, 1),
      createdAt: DateTime(2025, 1, 1),
    ),
    advance: 2000,
  );
  return (await DatabaseHelper.instance.getOrderById(id))!;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(_freshDb);

  test('balance is always total minus every payment', () async {
    Order order = await _orderWithAdvance();
    expect(order.paidAmount, 2000);
    expect(order.balance, 8000);

    final OrdersRepository repo = OrdersRepository();
    await repo.savePayment(
      Payment(
        orderId: order.id!,
        customerId: order.customerId,
        amount: 1500,
        paidOn: DateTime(2025, 1, 10),
      ),
    );
    order = (await DatabaseHelper.instance.getOrderById(order.id!))!;
    expect(order.balance, 6500);

    final List<Payment> payments = await DatabaseHelper.instance
        .getPaymentsByOrder(order.id!);
    expect(paidTotal(payments), order.paidAmount);
    expect(orderBalance(order, payments), order.balance);

    await repo.savePayment(
      Payment(
        orderId: order.id!,
        customerId: order.customerId,
        amount: 6500,
        paidOn: DateTime(2025, 1, 11),
      ),
    );
    order = (await DatabaseHelper.instance.getOrderById(order.id!))!;
    expect(order.balance, 0);

    final Payment editable = payments.firstWhere(
      (Payment payment) => payment.amount == 1500,
    );
    await repo.savePayment(
      Payment(
        id: editable.id,
        orderId: order.id!,
        customerId: order.customerId,
        amount: 500,
        paidOn: editable.paidOn,
      ),
    );
    order = (await DatabaseHelper.instance.getOrderById(order.id!))!;
    expect(order.paidAmount, 9000);
    expect(order.balance, 1000);

    await repo.deletePayment(editable.id!);
    order = (await DatabaseHelper.instance.getOrderById(order.id!))!;
    expect(order.balance, 1500);

    await repo.deleteOrder(order.id!);
    expect(
      await DatabaseHelper.instance.getPaymentsByOrder(order.id!),
      isEmpty,
    );
  });

  test('delivery options keep or clear the khata', () async {
    final Order order = await _orderWithAdvance();
    final OrdersRepository repo = OrdersRepository();

    await repo.markDelivered(order.id!);
    Order updated = (await DatabaseHelper.instance.getOrderById(order.id!))!;
    expect(updated.status, OrderStatus.delivered);
    expect(updated.balance, 8000);

    await repo.receivePaymentAndDeliver(
      updated,
      updated.balance,
      DateTime(2025, 1, 20),
      'Paid at delivery',
    );
    updated = (await DatabaseHelper.instance.getOrderById(order.id!))!;
    expect(updated.status, OrderStatus.delivered);
    expect(updated.balance, 0);
  });

  for (final Locale locale in <Locale>[
    const Locale('en'),
    const Locale('ur'),
  ]) {
    for (final ThemeData theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      testWidgets('detail screens render at 360dp ${locale.languageCode} '
          '${theme.brightness.name}', (WidgetTester tester) async {
        addTearDown(() async {
          await tester.binding.setSurfaceSize(null);
        });
        await tester.binding.setSurfaceSize(const Size(360, 800));
        late Order order;
        late Customer customer;
        await tester.runAsync(() async {
          await _freshDb();
          order = await _orderWithAdvance();
        });
        // A customer without an id skips the DB load, keeping this layout test
        // free of pending database timers.
        customer = Customer(
          name: 'Hanif',
          phone: '03001234567',
          customerNo: 12,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 2),
        );

        Widget app(Widget home) => MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: home,
        );

        final AppLocalizations l10n = await AppLocalizations.delegate.load(
          locale,
        );

        await tester.pumpWidget(app(OrderDetailScreen(order: order)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
        // Only the centered Receive payment button remains.
        expect(find.text(l10n.receivePaymentAction), findsOneWidget);
        expect(find.text(l10n.addPaymentButton), findsNothing);

        // A cleared order hides the payment action and shows Cleared.
        await tester.pumpWidget(
          app(
            OrderDetailScreen(
              key: const ValueKey<String>('cleared-order'),
              order: Order(
                customerId: order.customerId,
                garmentType: order.garmentType,
                quantity: order.quantity,
                price: order.price,
                paidAmount: order.price,
                deliveryDate: order.deliveryDate,
                createdAt: order.createdAt,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.receivePaymentAction), findsNothing);
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -1200),
        );
        await tester.pump();
        expect(find.text(l10n.clearedLabel), findsOneWidget);
        expect(find.text(l10n.noPayments), findsOneWidget);

        await tester.pumpWidget(app(CustomerDetailScreen(customer: customer)));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(CustomerDetailScreen), findsOneWidget);
      });
    }
  }
}
