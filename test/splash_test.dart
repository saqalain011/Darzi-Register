import 'dart:async';

import 'package:darzi_register/features/dashboard/dashboard_animator.dart';
import 'package:darzi_register/features/dashboard/dashboard_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/payment.dart';
import 'package:darzi_register/screens/dashboard_screen.dart';
import 'package:darzi_register/services/startup_cache.dart';
import 'package:darzi_register/screens/main_shell.dart';
import 'package:darzi_register/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

Widget _app({required Widget home, bool reduceMotion = false}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: reduceMotion
        ? MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 800),
              disableAnimations: true,
            ),
            child: home,
          )
        : home,
  );
}

Widget _router() => StartupRouter(
  preload: Future<void>.value(),
  resolveDestination: () async => const MainShell(),
);

void main() {
  testWidgets('cold launch shows animated splash then Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(home: _router()));
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(
      find.text('Measurements, orders and payments in one place.'),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    expect(find.byType(MainShell), findsOneWidget);
  });

  testWidgets('reopen also shows the animated splash', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(home: _router()));
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(
      find.text('Measurements, orders and payments in one place.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.byType(MainShell), findsOneWidget);
  });

  testWidgets('reduce motion shows both instantly and holds briefly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(home: _router(), reduceMotion: true));
    await tester.pump();
    expect(
      find.text('Measurements, orders and payments in one place.'),
      findsOneWidget,
    );
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(MainShell), findsOneWidget);
  });

  testWidgets('splash waits for preload before navigating', (
    WidgetTester tester,
  ) async {
    final Completer<void> preload = Completer<void>();
    await tester.pumpWidget(
      _app(
        home: StartupRouter(
          preload: preload.future,
          resolveDestination: () async => const MainShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);

    preload.complete();
    await tester.pumpAndSettle();
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('preloaded cache means no skeleton on the first tab frame', (
    WidgetTester tester,
  ) async {
    final Customer customer = Customer(
      id: 1,
      customerNo: 12,
      name: 'Hanif',
      phone: '03001234567',
      createdAt: DateTime(2025, 1, 1),
    );
    final Order order = Order(
      id: 1,
      customerId: 1,
      customerName: 'Hanif',
      garmentType: GarmentType.shalwarKameez,
      price: 1000,
      deliveryDate: DateTime(2025, 2, 1),
      createdAt: DateTime(2025, 1, 1),
    );
    StartupCache.dashboardRows = DashboardRows(
      orders: <Order>[order],
      payments: const <Payment>[],
      customers: <Customer>[customer],
    );
    StartupCache.customers = <Customer>[customer];
    StartupCache.orders = <Order>[order];
    addTearDown(() {
      StartupCache.dashboardRows = null;
      StartupCache.customers = null;
      StartupCache.orders = null;
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
    await tester.pump();

    final AppLocalizations l10n = await AppLocalizations.delegate.load(
      const Locale('en'),
    );

    // No shimmer on the very first frame when the cache is filled.
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Skeletonizer && widget.enabled,
      ),
      findsNothing,
    );
    // The first screen already renders values derived from the cached order.
    expect(find.text(l10n.nothingDueToday), findsOneWidget);
    // The cached first frame still runs the entrance, so Home becomes visible
    // instead of staying transparent forever.
    final Finder entrance = find
        .ancestor(
          of: find.text(l10n.nothingDueToday),
          matching: find.byType(DashboardEntrance),
        )
        .first;
    expect(tester.widget<DashboardEntrance>(entrance).animation.value, 0);
    await tester.pumpAndSettle();
    expect(tester.widget<DashboardEntrance>(entrance).animation.value, 1);
    // The other tabs read the same cache on their first build.
    expect(find.text('Hanif', skipOffstage: false), findsWidgets);
  });
}
