import 'package:darzi_register/features/orders/orders_logic.dart';
import 'package:darzi_register/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

Order order(
  int id, {
  required DateTime date,
  String status = OrderStatus.pending,
  String name = 'Hanif',
  String phone = '0342-1234567',
  double price = 1000,
  double paid = 0,
  bool hasDate = true,
}) {
  return Order(
    id: id,
    customerId: id,
    customerName: name,
    customerPhone: phone,
    garmentType: GarmentType.shalwarKameez,
    price: price,
    paidAmount: paid,
    deliveryDate: date,
    hasDeliveryDate: hasDate,
    status: status,
    createdAt: DateTime(2026, 11, 1),
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 1, 15, 30);

  test('groupOrders splits active orders by calendar day', () {
    final List<Order> orders = <Order>[
      order(1, date: now.subtract(const Duration(days: 1))),
      order(2, date: now),
      order(3, date: now.add(const Duration(days: 1))),
      order(4, date: now.add(const Duration(days: 7))),
      order(5, date: now.add(const Duration(days: 8))),
      order(6, date: now, hasDate: false),
    ];

    final List<OrderGroup> groups = groupOrders(orders, now);
    expect(
      groups.map((OrderGroup group) => group.key).toList(),
      <OrderGroupKey>[
        OrderGroupKey.overdue,
        OrderGroupKey.today,
        OrderGroupKey.tomorrow,
        OrderGroupKey.thisWeek,
        OrderGroupKey.later,
      ],
    );
    expect(groups.first.orders.single.id, 1);
    expect(groups[3].orders.single.id, 4);
    expect(groups.last.orders.map((Order o) => o.id), <int>[5, 6]);
  });

  test('groupOrders sorts active ascending and delivered descending', () {
    final List<Order> orders = <Order>[
      order(4, date: now),
      order(2, date: now.add(const Duration(days: 2))),
      order(1, date: now),
      order(
        9,
        date: now.subtract(const Duration(days: 2)),
        status: OrderStatus.delivered,
      ),
      order(
        10,
        date: now.subtract(const Duration(days: 1)),
        status: OrderStatus.delivered,
      ),
    ];

    final List<OrderGroup> groups = groupOrders(orders, now);
    final OrderGroup today = groups.firstWhere(
      (OrderGroup group) => group.key == OrderGroupKey.today,
    );
    expect(today.orders.map((Order o) => o.id), <int>[1, 4]);
    expect(groups.last.key, OrderGroupKey.delivered);
    expect(groups.last.orders.map((Order o) => o.id), <int>[10, 9]);
  });

  test('filterOrders matches status, name, phone digits and order number', () {
    final List<Order> orders = <Order>[
      order(1038, date: now, name: 'Hanif', phone: '0342-1234567'),
      order(7, date: now, name: 'احمد', phone: '0300-1112233'),
      order(
        8,
        date: now,
        name: 'Ali',
        phone: '0301-9998877',
        status: OrderStatus.ready,
      ),
    ];

    expect(filterOrders(orders, null, '').length, 3);
    expect(filterOrders(orders, OrderStatus.ready, '').single.id, 8);
    expect(filterOrders(orders, null, 'han').single.id, 1038);
    expect(filterOrders(orders, null, 'احمد').single.id, 7);
    expect(filterOrders(orders, null, '03421234567').single.id, 1038);
    expect(filterOrders(orders, null, '#1038').single.id, 1038);
    expect(filterOrders(orders, null, 'missing'), isEmpty);
  });

  test('counts and remaining maths handle overpayment and zero totals', () {
    final List<Order> orders = <Order>[
      order(1, date: now, price: 1000, paid: 400),
      order(2, date: now, price: 1000, paid: 1500),
      order(3, date: now, status: OrderStatus.delivered, price: 0),
    ];

    expect(statusCounts(orders)[OrderStatus.pending], 2);
    expect(statusCounts(orders)[OrderStatus.delivered], 1);
    expect(activeOrderCount(orders), 2);
    expect(orders[1].balance, -500);
    expect(totalRemaining(orders), 100);
    expect(paymentProgress(orders[0]), closeTo(0.4, 1e-9));
    expect(paymentProgress(orders[1]), 1);
    expect(paymentProgress(orders[2]), 0);
  });

  test('dateLabel uses today, tomorrow, late, in-days and short dates', () {
    const DateLabelStrings strings = DateLabelStrings(
      today: 'Today',
      tomorrow: 'Tomorrow',
      daysLate: 'days late',
      inDays: 'In N days',
      noDate: 'No date',
    );
    String label(Order value) => dateLabel(
      value,
      now,
      strings: strings,
      shortDate: (DateTime date) => '5 Dec',
    );

    expect(label(order(1, date: now)), 'Today');
    expect(label(order(2, date: now.add(const Duration(days: 1)))), 'Tomorrow');
    expect(
      label(order(3, date: now.subtract(const Duration(days: 2)))),
      '2 days late',
    );
    expect(
      label(order(4, date: now.add(const Duration(days: 3)))),
      'In 3 days',
    );
    expect(label(order(5, date: now.add(const Duration(days: 8)))), '5 Dec');
    expect(label(order(6, date: now, hasDate: false)), 'No date');
    expect(
      label(
        order(
          7,
          date: now.subtract(const Duration(days: 1)),
          status: OrderStatus.delivered,
        ),
      ),
      '5 Dec',
    );
  });
}
