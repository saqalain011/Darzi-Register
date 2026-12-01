import '../../db/database_helper.dart';
import '../../models/customer.dart';

/// Read/write entry point for the Customers screen and wizard.
class CustomersRepository {
  CustomersRepository({DatabaseHelper? database})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;

  Future<List<Customer>> fetchAll() => _database.getCustomersWithSummary();
  Future<int> nextNumber() => _database.nextCustomerNumber();
  Future<bool> numberUsed(int number, {int? excludeId}) =>
      _database.isCustomerNumberUsed(number, excludeId: excludeId);
}
