import 'package:flutter/foundation.dart';

/// Shared tab state so dashboard actions can navigate the shell.
class MainTabController extends ChangeNotifier {
  MainTabController._();

  static final MainTabController instance = MainTabController._();

  int _selectedIndex = 0;
  String? _pendingStatusFilter;
  bool _focusCustomersSearch = false;

  int get selectedIndex => _selectedIndex;

  void selectTab(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void goToOrders(String? statusFilter) {
    _pendingStatusFilter = statusFilter;
    _selectedIndex = 3;
    notifyListeners();
  }

  void goToCustomersAndFocusSearch() {
    _focusCustomersSearch = true;
    _selectedIndex = 1;
    notifyListeners();
  }

  String? consumeStatusFilter() {
    final String? filter = _pendingStatusFilter;
    _pendingStatusFilter = null;
    return filter;
  }

  bool consumeFocusSearch() {
    final bool focus = _focusCustomersSearch;
    _focusCustomersSearch = false;
    return focus;
  }
}
