import 'package:darzi_register/theme.dart';
import 'package:darzi_register/ui/design/app_icons.dart';
import 'package:darzi_register/widgets/app_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<AppBottomBarDestination> destinations({
  bool withHome = false,
  int badge = 0,
}) {
  final List<AppBottomBarDestination> items = <AppBottomBarDestination>[
    if (withHome)
      const AppBottomBarDestination(
        index: 0,
        icon: AppIcons.home,
        label: 'Home',
      ),
    AppBottomBarDestination(
      index: withHome ? 1 : 0,
      icon: AppIcons.users,
      label: 'Customers',
    ),
    AppBottomBarDestination(
      index: withHome ? 2 : 1,
      icon: AppIcons.userPlus,
      label: 'Add',
      isAdd: true,
    ),
    AppBottomBarDestination(
      index: withHome ? 3 : 2,
      icon: AppIcons.order,
      label: 'Orders',
      badge: badge,
    ),
    AppBottomBarDestination(
      index: withHome ? 4 : 3,
      icon: AppIcons.settings,
      label: 'Settings',
    ),
  ];
  return items;
}

Widget harness(
  List<AppBottomBarDestination> items,
  int selected,
  ValueChanged<int> onSelect,
  VoidCallback onAdd,
) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: AppBottomBar(
        destinations: items,
        selectedIndex: selected,
        onDestinationSelected: onSelect,
        onAdd: onAdd,
      ),
    ),
  );
}

void main() {
  testWidgets('builds four slots and keeps Add as an action', (
    WidgetTester tester,
  ) async {
    final List<int> selected = <int>[];
    int adds = 0;
    await tester.pumpWidget(
      harness(destinations(), 2, selected.add, () => adds++),
    );

    expect(
      tester.widget<AppBottomBar>(find.byType(AppBottomBar)).destinations,
      hasLength(4),
    );

    await tester.tap(find.text('Orders'));
    await tester.pump();
    expect(selected, <int>[2]);

    await tester.tap(find.text('Add'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(adds, 1);
    expect(selected, <int>[2]);
  });

  testWidgets('five slots put Add in the exact middle', (
    WidgetTester tester,
  ) async {
    final List<AppBottomBarDestination> items = destinations(withHome: true);
    await tester.pumpWidget(harness(items, 2, (_) {}, () {}));

    expect(items[2].isAdd, isTrue);
    final List<String?> labels = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text text) => text.data)
        .toList();
    expect(labels, <String?>['Home', 'Customers', 'Add', 'Orders', 'Settings']);
    expect(labels.indexOf('Add'), 2);
  });

  testWidgets('badge shows overdue counts and formats 99+', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(harness(destinations(badge: 2), 0, (_) {}, () {}));
    expect(find.text('2'), findsOneWidget);

    await tester.pumpWidget(
      harness(destinations(badge: 120), 0, (_) {}, () {}),
    );
    expect(find.text('99+'), findsOneWidget);

    await tester.pumpWidget(harness(destinations(), 0, (_) {}, () {}));
    expect(find.text('99+'), findsNothing);
  });

  testWidgets('selected slot is marked and bar fits 320dp at 1.4x scale', (
    WidgetTester tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
      tester.view.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.binding.setSurfaceSize(const Size(320, 640));
    tester.view.platformDispatcher.textScaleFactorTestValue = 1.4;

    await tester.pumpWidget(
      harness(destinations(withHome: true), 1, (_) {}, () {}),
    );
    await tester.pumpAndSettle();

    final Finder selectedPill = find.byWidgetPredicate(
      (Widget widget) => widget is AnimatedOpacity && widget.opacity == 1,
    );
    expect(selectedPill, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
