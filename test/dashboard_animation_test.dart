import 'package:darzi_register/features/dashboard/dashboard_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/payment.dart';
import 'package:darzi_register/screens/dashboard_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DashboardRepository _fakeRepository(DateTime now) {
  final List<Customer> customers = <Customer>[
    Customer(id: 1, name: 'Hanif', phone: '03001234567', createdAt: now),
  ];
  final List<Order> orders = <Order>[
    Order(
      id: 1,
      customerId: 1,
      customerName: 'Hanif',
      garmentType: GarmentType.waistcoat,
      quantity: 2,
      price: 400,
      paidAmount: 400,
      deliveryDate: now,
      status: OrderStatus.delivered,
      statusChangedAt: now,
      createdAt: now,
    ),
    Order(
      id: 2,
      customerId: 1,
      customerName: 'Hanif',
      garmentType: GarmentType.shalwarKameez,
      quantity: 3,
      price: 600,
      paidAmount: 100,
      deliveryDate: now,
      status: OrderStatus.ready,
      statusChangedAt: now,
      createdAt: now,
    ),
    Order(
      id: 3,
      customerId: 1,
      customerName: 'Hanif',
      garmentType: GarmentType.kameez,
      quantity: 1,
      price: 500,
      deliveryDate: now,
      createdAt: now,
    ),
  ];
  return DashboardRepository(
    fetchRows: () async => DashboardRows(
      orders: orders,
      payments: <Payment>[
        Payment(orderId: 1, customerId: 1, amount: 400, paidOn: now),
      ],
      customers: customers,
    ),
  );
}

Widget _app(Widget child, {bool reduceMotion = false, ThemeData? theme}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme ?? AppTheme.light,
    home: Builder(
      builder: (BuildContext context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child,
      ),
    ),
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 1, 12);

  testWidgets('reduced motion shows final values on the first frame', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        DashboardScreen(repository: _fakeRepository(now), now: now),
        reduceMotion: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();

    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Rs 1,000'), findsOneWidget);
  });

  testWidgets(
    'animations settle to final values and do not replay on rebuild',
    (WidgetTester tester) async {
      final GlobalKey<DashboardScreenState> key =
          GlobalKey<DashboardScreenState>();
      Widget screen() =>
          DashboardScreen(key: key, repository: _fakeRepository(now), now: now);

      await tester.pumpWidget(_app(screen()));
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(find.text('1/3'), findsOneWidget);
      expect(key.currentState?.entrancePlayed, isTrue);

      // Rebuilding the live Home tab must not replay the entrance.
      await tester.pumpWidget(_app(screen()));
      await tester.pump();
      expect(key.currentState?.entrancePlayed, isTrue);
      expect(find.text('1/3'), findsOneWidget);
    },
  );

  testWidgets('dark RTL dashboard settles without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        DashboardScreen(repository: _fakeRepository(now), now: now),
        theme: AppTheme.dark,
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('1/3'), findsOneWidget);
  });
}
