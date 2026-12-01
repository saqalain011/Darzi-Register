import 'package:flutter/material.dart';

import '../features/orders/overdue_count.dart';
import '../l10n/generated/app_localizations.dart';
import '../ui/design/app_icons.dart';
import '../widgets/app_bottom_bar.dart';
import 'add_customer_screen.dart';
import 'customers_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

/// Holds the flat bottom bar and the tab pages.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// Bar positions: 0 = Customers, 1 = Add, 2 = Orders, 3 = Settings.
  /// Adding a Home tab later means inserting its destination at the start of
  /// [_destinations] and shifting these indices by one.
  static const int _addBarIndex = 1;

  int _selectedIndex = 0;

  final GlobalKey<CustomersScreenState> _customersKey =
      GlobalKey<CustomersScreenState>();
  final GlobalKey<OrdersScreenState> _ordersKey =
      GlobalKey<OrdersScreenState>();

  List<Widget> get _pages => <Widget>[
    CustomersScreen(key: _customersKey),
    OrdersScreen(key: _ordersKey),
    const SettingsScreen(),
  ];

  int get _pageIndex {
    switch (_selectedIndex) {
      case 2:
        return 1;
      case 3:
        return 2;
      default:
        return 0;
    }
  }

  @override
  void initState() {
    super.initState();
    OverdueCountNotifier.refresh();
  }

  List<AppBottomBarDestination> _destinations(
    AppLocalizations l10n,
    int overdue,
  ) => <AppBottomBarDestination>[
    AppBottomBarDestination(
      index: 0,
      icon: AppIcons.users,
      label: l10n.customersTab,
    ),
    AppBottomBarDestination(
      index: _addBarIndex,
      icon: AppIcons.userPlus,
      label: l10n.addTab,
      isAdd: true,
    ),
    AppBottomBarDestination(
      index: 2,
      icon: AppIcons.order,
      label: l10n.ordersTab,
      badge: overdue,
    ),
    AppBottomBarDestination(
      index: 3,
      icon: AppIcons.settings,
      label: l10n.settingsTab,
    ),
  ];

  void _onDestinationChanged(int index) {
    if (index == _addBarIndex) {
      _openAddCustomerScreen();
      return;
    }
    setState(() => _selectedIndex = index);
    if (index == 0) _customersKey.currentState?.reload();
    if (index == 2) _ordersKey.currentState?.reload();
  }

  Future<void> _openAddCustomerScreen() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddCustomerScreen()),
    );
    if (saved == true) {
      await _customersKey.currentState?.reload();
      await OverdueCountNotifier.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(index: _pageIndex, children: _pages),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: OverdueCountNotifier.notifier,
        builder: (BuildContext context, int overdue, Widget? child) {
          return AppBottomBar(
            destinations: _destinations(l10n, overdue),
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationChanged,
            onAdd: _openAddCustomerScreen,
          );
        },
      ),
    );
  }
}
