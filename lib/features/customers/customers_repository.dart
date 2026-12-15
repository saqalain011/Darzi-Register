import '../../db/database_helper.dart';
import '../../models/customer.dart';
import '../../services/order_photo_service.dart';

/// Read/write entry point for the Customers screen and wizard.
class CustomersRepository {
  CustomersRepository({DatabaseHelper? database, this.fetchCustomers})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;
  final OrderPhotoService _photos = OrderPhotoService.instance;
  final Future<List<Customer>> Function()? fetchCustomers;

  Future<List<Customer>> fetchAll() =>
      fetchCustomers?.call() ?? _database.getCustomersWithSummary();
  Future<int> nextNumber() => _database.nextCustomerNumber();
  Future<bool> numberUsed(int number, {int? excludeId}) =>
      _database.isCustomerNumberUsed(number, excludeId: excludeId);

  /// Deletes the customer, their orders and their photo folders.
  Future<int> delete(int id) async {
    final List<int> orderIds = await _database.getOrderIdsForCustomer(id);
    final int deleted = await _database.deleteCustomer(id);
    for (final int orderId in orderIds) {
      await _photos.deleteOrderFolder(orderId);
    }
    return deleted;
  }

  Future<int> save(Customer customer) => customer.id == null
      ? _database.insertCustomer(customer)
      : _database.updateCustomer(customer);
}
