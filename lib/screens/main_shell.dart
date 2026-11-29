import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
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

  Widget _addIcon(ColorScheme colors) {
    return Container(
      width: 40,
      height: 32,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.add_circle_outline, color: colors.onPrimary, size: 22),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(index: _pageIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationChanged,
        indicatorColor: colors.primaryContainer,
        backgroundColor: colors.surfaceContainer,
        destinations: <Widget>[
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: l10n.customersTab,
          ),
          NavigationDestination(
            icon: _addIcon(colors),
            selectedIcon: _addIcon(colors),
            label: l10n.addTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.ordersTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settingsTab,
          ),
        ],
      ),
    );
  }
}
