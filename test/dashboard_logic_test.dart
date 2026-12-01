import 'package:darzi_register/features/dashboard/dashboard_logic.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/payment.dart';
import 'package:flutter_test/flutter_test.dart';

Order order(
  int id, {
  required DateTime date,
  String status = OrderStatus.pending,
  int quantity = 1,
  double price = 100,
  double paid = 0,
  int customerId = 1,
  String name = 'Hanif',
  DateTime? changedAt,
  bool hasDate = true,
}) {
  return Order(
    id: id,
    customerId: customerId,
    customerName: name,
    garmentType: GarmentType.shalwarKameez,
    quantity: quantity,
    price: price,
    paidAmount: paid,
    deliveryDate: date,
    hasDeliveryDate: hasDate,
    status: status,
    statusChangedAt: changedAt,
    createdAt: DateTime(2026, 11, 1),
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 1, 15);

  test('todayStats counts today, ready, overdue and clamped dues', () {
    final List<Order> orders = <Order>[
      order(1, date: now, status: OrderStatus.delivered),
      order(2, date: now),
      order(
        3,
        date: now.add(const Duration(days: 1)),
        status: OrderStatus.ready,
      ),
      order(4, date: now.subtract(const Duration(days: 1))),
      order(5, date: now, price: 100, paid: 150, customerId: 2),
      order(6, date: now, price: 0),
    ];
    final TodayStats stats = todayStats(orders, now);

    expect(stats.dueToday, 4);
    expect(stats.deliveredToday, 1);
    expect(stats.toGo, 3);
    expect(stats.ready, 1);
    expect(stats.overdue, 1);
    expect(stats.toCollect, 400);
    expect(stats.dueCustomers, 1);
  });

  test(
    'weekWorkload adds overdue pieces to today and ignores no-date orders',
    () {
      final List<Order> orders = <Order>[
        order(1, date: now, quantity: 2),
        order(2, date: now.subtract(const Duration(days: 2)), quantity: 3),
        order(3, date: now.add(const Duration(days: 7)), quantity: 9),
        order(4, date: now, hasDate: false, quantity: 5),
        order(5, date: now.add(const Duration(days: 3)), quantity: 6),
      ];
      final WeekWorkload week = weekWorkload(orders, now);

      expect(week.days.first.pieces, 5);
      expect(week.days[3].pieces, 6);
      expect(week.days[6].pieces, 0);
      expect(week.totalPieces, 11);
      expect(week.busiestIndex, 3);
      expect(week.isBusy, isTrue);
    },
  );

  test('weekWorkload ties go to the earliest day and threshold can be off', () {
    final List<Order> orders = <Order>[
      order(1, date: now, quantity: 3),
      order(2, date: now.add(const Duration(days: 2)), quantity: 3),
    ];
    final WeekWorkload week = weekWorkload(orders, now);

    expect(week.busiestIndex, 0);
    expect(week.isBusy, isFalse);
  });

  test('readyList sorts by status change and returns relative days', () {
    final List<Order> orders = <Order>[
      order(
        1,
        date: now,
        status: OrderStatus.ready,
        changedAt: now.subtract(const Duration(days: 2)),
      ),
      order(
        2,
        date: now,
        status: OrderStatus.ready,
        changedAt: now.subtract(const Duration(days: 1)),
      ),
      order(3, date: now, status: OrderStatus.ready, changedAt: now),
    ];

    final List<ReadyRow> rows = readyList(orders, now);
    expect(rows.map((ReadyRow row) => row.order.id).toList(), <int>[1, 2, 3]);
    expect(rows.map((ReadyRow row) => row.daysSince).toList(), <int>[2, 1, 0]);
  });

  test('dueSoonList sorts overdue first and no-date orders last', () {
    final List<Order> orders = <Order>[
      order(1, date: now.add(const Duration(days: 5))),
      order(2, date: now, hasDate: false),
      order(3, date: now.subtract(const Duration(days: 1))),
      order(4, date: now.add(const Duration(days: 1))),
    ];

    final DueSoonResult result = dueSoonList(orders, now, limit: 3);
    expect(result.total, 4);
    expect(result.orders.map((Order o) => o.id).toList(), <int>[3, 4, 1]);
  });

  test('topDues clamps overpayments and sorts by amount', () {
    final List<Order> orders = <Order>[
      order(1, date: now, price: 100, paid: 150, customerId: 1, name: 'A'),
      order(2, date: now, price: 500, paid: 50, customerId: 2, name: 'B'),
      order(3, date: now, price: 300, paid: 100, customerId: 2, name: 'B'),
    ];

    final TopDuesResult dues = topDues(orders);
    expect(dues.total, 1);
    expect(dues.customers.single.name, 'B');
    expect(dues.customers.single.amount, 650);
  });

  test('monthCollected splits buckets and flags the current one', () {
    final List<Payment> payments = <Payment>[
      Payment(
        orderId: 1,
        customerId: 1,
        amount: 100,
        paidOn: DateTime(2026, 12, 1),
      ),
      Payment(
        orderId: 2,
        customerId: 1,
        amount: 200,
        paidOn: DateTime(2026, 12, 10),
      ),
      Payment(
        orderId: 3,
        customerId: 2,
        amount: 300,
        paidOn: DateTime(2026, 11, 30),
      ),
    ];

    final MonthCollected result = monthCollected(payments, now);
    expect(result.monthTotal, 300);
    expect(result.collectedToday, 100);
    expect(result.buckets, <double>[100, 200, 0, 0]);
    expect(result.currentBucket, 0);
  });

  test('empty inputs return stable zeros', () {
    final TodayStats stats = todayStats(<Order>[], now);
    expect(stats.dueToday, 0);
    expect(stats.toCollect, 0);
    final WeekWorkload week = weekWorkload(<Order>[], now);
    expect(week.totalPieces, 0);
    expect(week.isBusy, isFalse);
    expect(topDues(<Order>[]).customers, isEmpty);
    expect(monthCollected(<Payment>[], now).monthTotal, 0);
  });
}
