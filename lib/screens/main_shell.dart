import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/app_bottom_bar.dart';
import 'add_customer_screen.dart';
import 'customers_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

/// Holds the Material 3 bottom navigation bar and the tab pages.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// Bar positions: 0 = Customers, 1 = Add, 2 = Orders, 3 = Settings.
  static const int _addBarIndex = 1;

  /// Starts on Customers. Add is an action, never a selected destination.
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

  void _onDestinationChanged(int index) {
    if (index == _addBarIndex) {
      // Open the wizard without changing the selected tab.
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
    if (saved == true) await _customersKey.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      // The raised Add circle extends 16dp above the bar; keep page content
      // clear of it as well as of the bar itself.
      body: Padding(
        padding: const EdgeInsets.only(bottom: AppBottomBar.addRaise),
        child: IndexedStack(index: _pageIndex, children: _pages),
      ),
      bottomNavigationBar: AppBottomBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationChanged,
        onAdd: _openAddCustomerScreen,
        customersLabel: l10n.customersTab,
        addLabel: l10n.addTab,
        ordersLabel: l10n.ordersTab,
        settingsLabel: l10n.settingsTab,
      ),
    );
  }
}
