import 'package:darzi_register/features/navigation/main_tab_controller.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/main_shell.dart';
import 'package:darzi_register/ui/design/app_icons.dart';
import 'package:darzi_register/widgets/app_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts on the Home tab', (WidgetTester tester) async {
    MainTabController.instance.selectTab(0);
    addTearDown(() => MainTabController.instance.selectTab(0));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(MainTabController.instance.selectedIndex, 0);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('bottom bar reserves the system navigation inset', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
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
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Orders first, so we can prove the bar keeps this tab.
    await tester.tap(find.byIcon(AppIcons.order));
    await tester.pumpAndSettle();
    // App bar title plus the bottom-bar label.
    expect(find.text('Orders'), findsNWidgets(2));

    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomBar),
        matching: find.byIcon(AppIcons.userPlus),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);

    // Going back should return to Orders, not to the default Customers tab.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Orders'), findsNWidgets(2));
  });

  testWidgets('the flat Add pill stays inside the bar and is tappable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    final Finder addButton = find.descendant(
      of: find.byType(AppBottomBar),
      matching: find.byIcon(AppIcons.userPlus),
    );
    final Rect buttonRect = tester.getRect(addButton);
    final Rect barRect = tester.getRect(find.byType(AppBottomBar));

    expect(buttonRect.top, greaterThanOrEqualTo(barRect.top));
    expect(buttonRect.bottom, lessThanOrEqualTo(barRect.bottom));

    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);
  });
}
