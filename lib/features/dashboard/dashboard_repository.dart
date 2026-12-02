import '../../db/database_helper.dart';
import '../../models/customer.dart';
import '../../models/order.dart';
import '../../models/payment.dart';
import '../customers/customers_repository.dart';

/// Raw rows for the dashboard; derived values are computed by pure functions.
class DashboardRows {
  const DashboardRows({
    required this.orders,
    required this.payments,
    this.customers = const <Customer>[],
  });

  final List<Order> orders;
  final List<Payment> payments;
  final List<Customer> customers;
}

class DashboardRepository {
  DashboardRepository({
    DatabaseHelper? database,
    Future<DashboardRows> Function()? fetchRows,
  }) : _database = database ?? DatabaseHelper.instance {
    _fetchRows = fetchRows;
  }

  final DatabaseHelper _database;
  Future<DashboardRows> Function()? _fetchRows;

  Future<DashboardRows> fetch() async {
    final Future<DashboardRows> Function()? override = _fetchRows;
    if (override != null) return override();
    final List<Order> orders = await _database.getOrders();
    final List<Payment> payments = await _database.getAllPayments();
    final List<Customer> customers = await CustomersRepository(
      database: _database,
    ).fetchAll();
    return DashboardRows(
      orders: orders,
      payments: payments,
      customers: customers,
    );
  }
}
