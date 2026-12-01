import '../../db/database_helper.dart';
import '../../features/customers/customers_refresh.dart';
import '../../models/order.dart';
import 'overdue_count.dart';

/// Single read entry point for the Orders tab.
///
/// The query joins the customer (id, name, phone) and the summed payments in
/// one database call; all filtering, grouping and maths are pure functions in
/// `orders_logic.dart`.
class OrdersRepository {
  OrdersRepository({DatabaseHelper? database, this.fetchOrders})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;
  final Future<List<Order>> Function()? fetchOrders;

  Future<List<Order>> fetchAll() =>
      fetchOrders?.call() ?? _database.getOrders();

  Future<void> setStatus(Order order, String status) async {
    final int? id = order.id;
    if (id == null) return;
    await _database.setOrderStatus(id, status);
    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
  }

  Future<void> receivePaymentAndDeliver(
    Order order,
    double amount,
    DateTime paidOn,
    String note,
  ) async {
    await _database.receivePaymentAndDeliver(order, amount, paidOn, note);
    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
  }
}
