import 'package:flutter/foundation.dart';

import '../features/customers/customers_repository.dart';
import '../features/dashboard/dashboard_repository.dart';
import '../features/orders/orders_repository.dart';
import '../models/customer.dart';
import '../models/order.dart';

/// In-memory cache filled while the splash is visible so the first tab build
/// already has real data (no skeleton at app open).
class StartupCache {
  const StartupCache._();

  static DashboardRows? dashboardRows;
  static List<Customer>? customers;
  static List<Order>? orders;

  static bool get isReady =>
      dashboardRows != null && customers != null && orders != null;

  /// Drops the preloaded rows after a restore or an account wipe so the next
  /// screens read the new database instead of the startup snapshot.
  static void clear() {
    dashboardRows = null;
    customers = null;
    orders = null;
  }

  /// Loads the three tabs in parallel. A failure in one source is logged and
  /// leaves that cache empty, so startup still reaches the first screen.
  static Future<void> preload() async {
    final List<Object?> values = await Future.wait<Object?>(<Future<Object?>>[
      _guard<DashboardRows>(DashboardRepository().fetch, 'dashboard'),
      _guard<List<Customer>>(CustomersRepository().fetchAll, 'customers'),
      _guard<List<Order>>(OrdersRepository().fetchAll, 'orders'),
    ]);
    dashboardRows = values[0] as DashboardRows?;
    customers = values[1] as List<Customer>?;
    orders = values[2] as List<Order>?;
  }

  static Future<T?> _guard<T>(Future<T> Function() load, String label) async {
    try {
      return await load();
    } catch (error) {
      debugPrint('Startup preload failed for $label: $error');
      return null;
    }
  }
}
