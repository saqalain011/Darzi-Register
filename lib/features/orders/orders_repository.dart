import '../../db/database_helper.dart';
import '../../features/customers/customers_refresh.dart';
import '../../models/order.dart';
import '../../models/order_photo.dart';
import '../../models/payment.dart';
import '../../services/order_photo_service.dart';
import 'overdue_count.dart';

/// Single read entry point for the Orders tab.
///
/// The query joins the customer (id, name, phone) and the summed payments in
/// one database call; all filtering, grouping and maths are pure functions in
/// `orders_logic.dart`.
class OrdersRepository {
  OrdersRepository({
    DatabaseHelper? database,
    this.fetchOrders,
    OrderPhotoService? photos,
  }) : _database = database ?? DatabaseHelper.instance,
       _photos = photos ?? OrderPhotoService.instance;

  final DatabaseHelper _database;
  final OrderPhotoService _photos;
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

  /// Adds a new payment or updates an existing one, then refreshes silently.
  Future<void> savePayment(Payment payment) async {
    if (payment.id == null) {
      await _database.addPayment(payment);
    } else {
      await _database.updatePayment(payment);
    }
    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
  }

  /// Deletes a payment without touching the order; refreshes all totals.
  Future<void> deletePayment(int id) async {
    await _database.deletePayment(id);
    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
  }

  /// Marks an order delivered, keeping any remaining balance as khata.
  Future<void> markDelivered(int id) async {
    await _database.setOrderDelivered(id);
    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
  }

  /// Deletes an order, its payments (cascade) and its photo folder.
  Future<void> deleteOrder(int id) async {
    await _database.deleteOrder(id);
    await _photos.deleteOrderFolder(id);
    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
  }

  /// Photos of one order, oldest first.
  Future<List<OrderPhoto>> photos(int orderId) =>
      _database.getOrderPhotos(orderId);

  /// Saves a picked temp photo to [orderId]; throws [OrderPhotoLimitReached]
  /// when the order already has three photos.
  Future<OrderPhoto> addPhoto(int orderId, String tempPath) async {
    final OrderPhoto photo = await _photos.addToOrder(orderId, tempPath);
    CustomersRefreshNotifier.notify();
    return photo;
  }

  /// Deletes one photo row and its file.
  Future<void> removePhoto(OrderPhoto photo) async {
    await _photos.removePhoto(photo);
    CustomersRefreshNotifier.notify();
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
