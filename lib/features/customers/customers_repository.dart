import '../../db/database_helper.dart';
import '../../models/customer.dart';

/// Read/write entry point for the Customers screen and wizard.
class CustomersRepository {
  CustomersRepository({DatabaseHelper? database, this.fetchCustomers})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;
  final Future<List<Customer>> Function()? fetchCustomers;

  Future<List<Customer>> fetchAll() =>
      fetchCustomers?.call() ?? _database.getCustomersWithSummary();
  Future<int> nextNumber() => _database.nextCustomerNumber();
  Future<bool> numberUsed(int number, {int? excludeId}) =>
      _database.isCustomerNumberUsed(number, excludeId: excludeId);

  Future<int> delete(int id) => _database.deleteCustomer(id);

  Future<int> save(Customer customer) => customer.id == null
      ? _database.insertCustomer(customer)
      : _database.updateCustomer(customer);
}
