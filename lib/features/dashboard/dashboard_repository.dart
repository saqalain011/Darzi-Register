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

  /// Realistic rows used only to shimmer the real dashboard layout on the
  /// first load. No separate placeholder screen is drawn.
  static DashboardRows fake(DateTime now) {
    final List<Order> orders = <Order>[
      for (int index = 0; index < 4; index++)
        Order(
          id: index + 1,
          customerId: index + 1,
          customerName: <String>[
            'Abdul Rehman Khan',
            'Muhammad Awais',
            'Khursheed Ahmad',
            'Sana Mahmood',
          ][index],
          customerPhone: '0300-123456${index + 1}',
          garmentType: GarmentType.shalwarKameez,
          quantity: index + 1,
          price: 4500 + index * 500,
          paidAmount: index == 0 ? 1500 : 0,
          deliveryDate: now.add(Duration(days: index)),
          status: index < 2 ? OrderStatus.ready : OrderStatus.inProgress,
          createdAt: now.subtract(const Duration(days: 3)),
          statusChangedAt: now.subtract(Duration(days: index)),
        ),
    ];
    return DashboardRows(
      orders: orders,
      payments: <Payment>[
        for (int index = 0; index < 4; index++)
          Payment(
            id: index + 1,
            orderId: index + 1,
            customerId: index + 1,
            amount: 1500 + index * 250,
            paidOn: now.subtract(Duration(days: index)),
          ),
      ],
      customers: <Customer>[
        for (int index = 0; index < 4; index++)
          Customer(
            id: index + 1,
            customerNo: index + 1,
            name: orders[index].customerName!,
            phone: orders[index].customerPhone,
            createdAt: now.subtract(const Duration(days: 5)),
            due: orders[index].balance,
          ),
      ],
    );
  }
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
