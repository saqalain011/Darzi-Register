import 'package:darzi_register/main.dart';
import 'package:darzi_register/widgets/app_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts on the Customers tab', (WidgetTester tester) async {
    await tester.pumpWidget(const DarziRegisterApp());
    await tester.pumpAndSettle();

    expect(find.text('Customers'), findsOneWidget);
  });

  testWidgets('bottom bar reserves the system navigation inset', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DarziRegisterApp());
    await tester.pumpAndSettle();

    final double screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final Finder safeArea = find.descendant(
      of: find.byType(AppBottomBar),
      matching: find.byType(SafeArea),
    );
    expect(safeArea, findsOneWidget);

    final SafeArea safe = tester.widget<SafeArea>(safeArea);
    expect(safe.top, isFalse);
    expect(safe.bottom, isTrue);

    final Rect barRect = tester.getRect(find.byType(AppBottomBar));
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
    // App bar title plus the bottom-bar label.
    expect(find.text('Orders'), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.person_add_alt_1));
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);

    // Going back should return to Orders, not to the default Customers tab.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Orders'), findsNWidgets(2));
  });

  testWidgets('the raised Add button is tappable above the bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DarziRegisterApp());
    await tester.pumpAndSettle();

    final Finder addButton = find.byIcon(Icons.person_add_alt_1);
    final Rect buttonRect = tester.getRect(addButton);
    final Rect barRect = tester.getRect(find.byType(AppBottomBar));

    expect(buttonRect.top, lessThan(barRect.top));
    expect(barRect.top - buttonRect.top, closeTo(16, 4));

    await tester.tap(addButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);
  });
}
