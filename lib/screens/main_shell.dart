import 'package:flutter/material.dart';

import '../features/navigation/main_tab_controller.dart';
import '../features/orders/overdue_count.dart';
import '../l10n/generated/app_localizations.dart';
import '../ui/design/app_icons.dart';
import '../widgets/app_bottom_bar.dart';
import 'add_customer_screen.dart';
import 'customers_screen.dart';
import 'dashboard_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

/// Holds the flat bottom bar and the tab pages.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const int _homeIndex = 0;
  static const int _customersIndex = 1;
  static const int _addIndex = 2;
  static const int _ordersIndex = 3;
  static const int _settingsIndex = 4;

  final MainTabController _tabs = MainTabController.instance;
  final GlobalKey<DashboardScreenState> _dashboardKey =
      GlobalKey<DashboardScreenState>();
  final GlobalKey<CustomersScreenState> _customersKey =
      GlobalKey<CustomersScreenState>();
  final GlobalKey<OrdersScreenState> _ordersKey =
      GlobalKey<OrdersScreenState>();
  final GlobalKey<SettingsScreenState> _settingsKey =
      GlobalKey<SettingsScreenState>();

  // All four pages stay mounted, so their cached data and scroll offsets are
  // preserved across tab switches.
  List<Widget> get _pages => <Widget>[
    DashboardScreen(key: _dashboardKey),
    CustomersScreen(key: _customersKey),
    OrdersScreen(key: _ordersKey),
    SettingsScreen(key: _settingsKey),
  ];

  int get _pageIndex => switch (_tabs.selectedIndex) {
    _customersIndex => 1,
    _ordersIndex => 2,
    _settingsIndex => 3,
    _ => 0,
  };

  @override
  void initState() {
    super.initState();
    _tabs.addListener(_onTabsChanged);
    OverdueCountNotifier.refresh();
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabsChanged);
    super.dispose();
  }

  void _onTabsChanged() {
    if (!mounted) return;
    setState(() {});
    if (_tabs.selectedIndex == _customersIndex && _tabs.consumeFocusSearch()) {
      _customersKey.currentState?.focusSearch();
    }
    if (_tabs.selectedIndex == _ordersIndex) {
      _ordersKey.currentState?.applyStatusFilter(_tabs.consumeStatusFilter());
    }
  }

  List<AppBottomBarDestination> _destinations(
    AppLocalizations l10n,
    int overdue,
  ) => <AppBottomBarDestination>[
    AppBottomBarDestination(
      index: _homeIndex,
      icon: AppIcons.home,
      label: l10n.homeTab,
    ),
    AppBottomBarDestination(
      index: _customersIndex,
      icon: AppIcons.users,
      label: l10n.customersTab,
    ),
    AppBottomBarDestination(
      index: _addIndex,
      icon: AppIcons.userPlus,
      label: l10n.addTab,
      isAdd: true,
    ),
    AppBottomBarDestination(
      index: _ordersIndex,
      icon: AppIcons.order,
      label: l10n.ordersTab,
      badge: overdue,
    ),
    AppBottomBarDestination(
      index: _settingsIndex,
      icon: AppIcons.settings,
      label: l10n.settingsTab,
    ),
  ];

  void _onDestinationChanged(int index) {
    if (index == _addIndex) {
      _openAddCustomerScreen();
      return;
    }
    if (index == _tabs.selectedIndex) {
      switch (index) {
        case _homeIndex:
          _dashboardKey.currentState?.scrollToTop();
        case _customersIndex:
          _customersKey.currentState?.scrollToTop();
        case _ordersIndex:
          _ordersKey.currentState?.scrollToTop();
        case _settingsIndex:
          _settingsKey.currentState?.scrollToTop();
      }
      return;
    }
    _tabs.selectTab(index);
  }

  Future<void> _openAddCustomerScreen() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddCustomerScreen()),
    );
    if (saved == true) {
      await _customersKey.currentState?.reload(silent: true);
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
            selectedIndex: _tabs.selectedIndex,
            onDestinationSelected: _onDestinationChanged,
            onAdd: _openAddCustomerScreen,
          );
        },
      ),
    );
  }
}
