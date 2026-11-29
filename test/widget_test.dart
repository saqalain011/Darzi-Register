import 'package:darzi_register/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts on the Customers tab', (WidgetTester tester) async {
    await tester.pumpWidget(const DarziRegisterApp());
    await tester.pumpAndSettle();

    // The Customers placeholder title is visible on start-up.
    expect(find.text('Customers'), findsOneWidget);
  });

  testWidgets('bottom bar reserves the system navigation inset', (
    WidgetTester tester,
  ) async {
    // NavigationBar owns a SafeArea, so no manual padding is needed.
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DarziRegisterApp());
    await tester.pumpAndSettle();

    final double screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final Rect barRect = tester.getRect(find.byType(NavigationBar));

    // The bar fills the bottom including the safe area; its content is inset
    // above the gesture area by NavigationBar itself.
    expect(barRect.bottom, moreOrLessEquals(screenHeight));
    expect(barRect.height, greaterThan(48));
  });

  testWidgets('center Add button opens Add Customer and keeps the tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DarziRegisterApp());
    await tester.pumpAndSettle();

    // Switch to Orders first, so we can prove the bar keeps this tab.
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
    // App bar title plus the NavigationBar label.
    expect(find.text('Orders'), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);

    // Going back should return to Orders, not to the default Customers tab.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Orders'), findsNWidgets(2));
  });
}
