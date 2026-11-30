import '../../db/database_helper.dart';
import '../../models/order.dart';

/// Single read entry point for the Orders tab.
///
/// The query joins the customer (id, name, phone) and the summed payments in
/// one database call; all filtering, grouping and maths are pure functions in
/// `orders_logic.dart`.
class OrdersRepository {
  OrdersRepository({DatabaseHelper? database})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;

  Future<List<Order>> fetchAll() => _database.getOrders();
}
