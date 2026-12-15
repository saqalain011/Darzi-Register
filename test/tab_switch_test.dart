import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/customers_screen.dart';
import 'package:darzi_register/screens/dashboard_screen.dart';
import 'package:darzi_register/screens/main_shell.dart';
import 'package:darzi_register/screens/orders_screen.dart';
import 'package:darzi_register/screens/settings_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/skeleton_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

bool anySkeletonEnabled() => find
    .byWidgetPredicate(
      (Widget widget) => widget is Skeletonizer && widget.enabled,
      skipOffstage: false,
    )
    .evaluate()
    .isNotEmpty;

void main() {
  setUp(AppSkeleton.resetFirstLoadForTesting);

  testWidgets('all four tab pages stay alive and switching never shimmers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    // IndexedStack keeps every tab mounted, so data and scroll offsets survive.
    expect(find.byType(DashboardScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(CustomersScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(OrdersScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(SettingsScreen, skipOffstage: false), findsOneWidget);

    for (final String label in <String>[
      'Customers',
      'Orders',
      'Settings',
      'Home',
      'Customers',
      'Home',
      'Orders',
      'Settings',
      'Home',
    ]) {
      final Finder tab = find.text(label);
      expect(tab, findsOneWidget);
      await tester.tap(tab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(anySkeletonEnabled(), isFalse, reason: 'tab $label');
    }
  });
}
