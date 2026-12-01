import '../../db/database_helper.dart';
import '../../models/order.dart';
import '../../models/payment.dart';

/// Raw rows for the dashboard; derived values are computed by pure functions.
class DashboardRows {
  const DashboardRows({required this.orders, required this.payments});

  final List<Order> orders;
  final List<Payment> payments;
}

class DashboardRepository {
  DashboardRepository({DatabaseHelper? database})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;

  Future<DashboardRows> fetch() async {
    final List<Order> orders = await _database.getOrders();
    final List<Payment> payments = await _database.getAllPayments();
    return DashboardRows(orders: orders, payments: payments);
  }
}
