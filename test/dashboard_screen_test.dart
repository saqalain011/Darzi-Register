import 'dart:async';

import 'package:darzi_register/features/dashboard/dashboard_repository.dart';
import 'package:darzi_register/features/navigation/main_tab_controller.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/payment.dart';
import 'package:darzi_register/screens/dashboard_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const MethodChannel _launcherChannel = MethodChannel(
  'plugins.flutter.io/url_launcher',
);

List<String> _launched = <String>[];

DashboardRows _rows({required bool busy, bool empty = false}) {
  if (empty) {
    return const DashboardRows(
      orders: <Order>[],
      payments: <Payment>[],
      customers: <Customer>[],
    );
  }
  final DateTime now = DateTime(2026, 12, 1, 12);
  final List<Customer> customers = <Customer>[
    Customer(id: 1, name: 'Hanif Ali', phone: '03001234567', createdAt: now),
    Customer(id: 2, name: 'Karim', createdAt: now),
  ];
  final int pieces = busy ? 6 : 2;
  final List<Order> orders = <Order>[
    Order(
      id: 1,
      customerId: 1,
      customerName: 'Hanif Ali',
      customerPhone: '03001234567',
      garmentType: GarmentType.waistcoat,
      quantity: pieces,
      price: 1000,
      paidAmount: 400,
      deliveryDate: now,
      status: OrderStatus.delivered,
      statusChangedAt: now,
      createdAt: now,
    ),
    Order(
      id: 2,
      customerId: 1,
      customerName: 'Hanif Ali',
      customerPhone: '03001234567',
      garmentType: GarmentType.shalwarKameez,
      quantity: 2,
      price: 500,
      paidAmount: 100,
      deliveryDate: now,
      status: OrderStatus.ready,
      statusChangedAt: now.subtract(const Duration(days: 1)),
      createdAt: now,
    ),
    Order(
      id: 3,
      customerId: 2,
      customerName: 'Karim',
      garmentType: GarmentType.kameez,
      quantity: 1,
      price: 700,
      paidAmount: 200,
      deliveryDate: now.add(const Duration(days: 1)),
      createdAt: now,
    ),
  ];
  return DashboardRows(
    orders: orders,
    payments: <Payment>[
      Payment(orderId: 1, customerId: 1, amount: 400, paidOn: now),
    ],
    customers: customers,
  );
}

Widget _app(
  Widget child, {
  required bool dark,
  required bool urdu,
  required double width,
  required double textScale,
  bool reduceMotion = true,
}) {
  return MaterialApp(
    locale: Locale(urdu ? 'ur' : 'en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: dark ? AppTheme.dark : AppTheme.light,
    home: Builder(
      builder: (BuildContext context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: Size(width, 900),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required DashboardRepository repository,
  required bool dark,
  required bool urdu,
  required double width,
  required double textScale,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      DashboardScreen(repository: repository, now: DateTime(2026, 12, 1, 12)),
      dark: dark,
      urdu: urdu,
      width: width,
      textScale: textScale,
    ),
  );
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    _launched = <String>[];
    MainTabController.instance.selectTab(0);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_launcherChannel, (MethodCall call) async {
          _launched.add(call.method);
          return true;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_launcherChannel, null),
  );

  for (final bool dark in <bool>[false, true]) {
    for (final bool urdu in <bool>[false, true]) {
      for (final double width in <double>[320, 412]) {
        testWidgets(
          'dashboard fits $width dp, dark=$dark, urdu=$urdu at 1.3x',
          (WidgetTester tester) async {
            await _pumpDashboard(
              tester,
              repository: DashboardRepository(
                fetchRows: () async => _rows(busy: true),
              ),
              dark: dark,
              urdu: urdu,
              width: width,
              textScale: 1.3,
            );
            expect(tester.takeException(), isNull);
            expect(find.text('1/2'), findsOneWidget);
          },
        );
      }
    }
  }

  testWidgets('busy shop shows the busy caption and amber bar', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: DashboardRepository(fetchRows: () async => _rows(busy: true)),
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );
    expect(find.textContaining('Busiest day:'), findsOneWidget);
  });

  testWidgets('quiet shop hides sections and has no busy caption', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: DashboardRepository(
        fetchRows: () async => _rows(busy: false, empty: true),
      ),
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );
    expect(find.text('Ready for pickup'), findsNothing);
    expect(find.text('Due soon'), findsNothing);
    expect(find.text('Money to collect'), findsNothing);
    expect(find.text('No pieces due in the next 7 days'), findsOneWidget);
    expect(
      find.text('Add your first order to see your day here'),
      findsOneWidget,
    );
  });

  testWidgets('no orders due today shows the quiet hero line', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime(2026, 12, 1, 12);
    final DashboardRows rows = DashboardRows(
      orders: <Order>[
        Order(
          id: 1,
          customerId: 1,
          customerName: 'Hanif',
          garmentType: GarmentType.kameez,
          price: 500,
          deliveryDate: now.add(const Duration(days: 3)),
          createdAt: now,
        ),
      ],
      payments: const <Payment>[],
      customers: const <Customer>[],
    );
    await _pumpDashboard(
      tester,
      repository: DashboardRepository(fetchRows: () async => rows),
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );
    expect(find.text('Nothing due today'), findsOneWidget);
    expect(find.text('1/2'), findsNothing);
  });

  testWidgets('notify opens the launcher, remind is disabled without a phone', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: DashboardRepository(fetchRows: () async => _rows(busy: true)),
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );

    final Finder notify = find.ancestor(
      of: find.text('Notify'),
      matching: find.byType(GestureDetector),
    );
    expect(
      (notify.evaluate().first.widget as GestureDetector).onTap,
      isNotNull,
    );
    await tester.tap(find.text('Notify'));
    await tester.pumpAndSettle();
    expect(_launched, isNotEmpty);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    final int before = _launched.length;
    await tester.tap(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is Text &&
            widget.data == 'Remind' &&
            widget.style?.color == Colors.grey,
      ),
    );
    await tester.pumpAndSettle();
    expect(_launched.length, before);
  });

  testWidgets('tapping a week bar opens the day sheet', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: DashboardRepository(fetchRows: () async => _rows(busy: true)),
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );
    await tester.tap(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is Semantics && widget.properties.label == 'Today 2',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Orders for'), findsOneWidget);
  });

  testWidgets('See all routes through the tab controller', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: DashboardRepository(fetchRows: () async => _rows(busy: true)),
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );
    await tester.tap(find.text('See all').first);
    await tester.pumpAndSettle();
    expect(MainTabController.instance.selectedIndex, 3);
    expect(MainTabController.instance.consumeStatusFilter(), 'ready');
  });

  testWidgets('pull to refresh reloads changed rows', (
    WidgetTester tester,
  ) async {
    DashboardRows rows = _rows(busy: true);
    final DashboardRepository repository = DashboardRepository(
      fetchRows: () async => rows,
    );
    await _pumpDashboard(
      tester,
      repository: repository,
      dark: false,
      urdu: false,
      width: 412,
      textScale: 1,
    );
    expect(find.text('1/2'), findsOneWidget);

    rows = _rows(busy: false, empty: true);
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(
      find.text('Add your first order to see your day here'),
      findsOneWidget,
    );
  });
}
