import 'package:darzi_register/features/orders/orders_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/screens/orders_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Order sample(
  int id, {
  required DateTime date,
  String name = 'Hanif',
  String status = OrderStatus.pending,
}) {
  return Order(
    id: id,
    customerId: id,
    customerName: name,
    customerPhone: '0342-1234567',
    garmentType: GarmentType.shalwarKameez,
    quantity: 1,
    price: 1000,
    deliveryDate: date,
    status: status,
    createdAt: DateTime(2026, 11, 1),
  );
}

Widget harness(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: child,
  );
}

Future<void> settleLoad(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pumpAndSettle();
}

void main() {
  final DateTime today = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  testWidgets('groups, filters and searches with a fake repository', (
    WidgetTester tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
    await tester.binding.setSurfaceSize(const Size(800, 900));

    List<Order> orders = <Order>[
      sample(1, date: today.subtract(const Duration(days: 1))),
      sample(2, date: today, name: 'Ali'),
      sample(3, date: today, status: OrderStatus.delivered),
    ];
    final OrdersRepository repository = OrdersRepository(
      fetchOrders: () async => List<Order>.from(orders),
    );

    await tester.pumpWidget(harness(OrdersScreen(repository: repository)));
    await settleLoad(tester);

    expect(find.text('Overdue · 1'), findsOneWidget);
    expect(find.text('Today · 1'), findsOneWidget);
    expect(find.text('Delivered · 1'), findsOneWidget);
    expect(find.byType(OrderCard), findsNWidgets(3));

    await tester.tap(find.text('Pending (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderCard), findsNWidgets(2));
    expect(find.text('Delivered · 1'), findsNothing);

    await tester.tap(find.text('All (3)'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'ali');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.byType(OrderCard), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('empty and filtered-empty states are shown', (
    WidgetTester tester,
  ) async {
    List<Order> orders = <Order>[];
    final OrdersRepository repository = OrdersRepository(
      fetchOrders: () async => List<Order>.from(orders),
    );
    await tester.pumpWidget(harness(OrdersScreen(repository: repository)));
    await settleLoad(tester);

    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);

    orders = <Order>[sample(4, date: today)];
    final OrdersScreenState state = tester.state<OrdersScreenState>(
      find.byType(OrdersScreen),
    );
    final Future<void> reloading = state.reload();
    await tester.pump(const Duration(milliseconds: 450));
    await reloading;
    await tester.pumpAndSettle();
    expect(find.byType(OrderCard), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('No matching orders'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
  });

  testWidgets('fits a 320dp screen at 1.3x text scale', (
    WidgetTester tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
      tester.view.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.binding.setSurfaceSize(const Size(320, 900));
    tester.view.platformDispatcher.textScaleFactorTestValue = 1.3;

    final OrdersRepository repository = OrdersRepository(
      fetchOrders: () async => <Order>[
        sample(5, date: today),
        sample(6, date: today, name: 'Ali'),
      ],
    );
    await tester.pumpWidget(harness(OrdersScreen(repository: repository)));
    await settleLoad(tester);

    expect(find.byType(OrderCard), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
