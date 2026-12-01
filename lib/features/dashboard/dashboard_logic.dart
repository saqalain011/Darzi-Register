import '../../models/order.dart';
import '../../models/payment.dart';
import '../../utils/formatters.dart';

/// Threshold at which a week day is highlighted as busy.
const int busyThreshold = 6;

/// Counts shown in the dashboard hero.
class TodayStats {
  const TodayStats({
    required this.dueToday,
    required this.deliveredToday,
    required this.toGo,
    required this.ready,
    required this.overdue,
    required this.toCollect,
    required this.dueCustomers,
  });

  final int dueToday;
  final int deliveredToday;
  final int toGo;
  final int ready;
  final int overdue;
  final double toCollect;
  final int dueCustomers;
}

TodayStats todayStats(List<Order> orders, DateTime now) {
  final DateTime today = dateOnly(now);
  bool isToday(Order order) =>
      order.hasDeliveryDate &&
      dateOnly(order.deliveryDate).compareTo(today) == 0;
  bool notDelivered(Order order) => order.status != OrderStatus.delivered;

  final List<Order> due = orders.where(isToday).toList();
  final int delivered = due
      .where((Order order) => order.status == OrderStatus.delivered)
      .length;
  final double collect = orders.fold<double>(
    0,
    (double sum, Order order) => sum + (order.balance > 0 ? order.balance : 0),
  );
  final int dueCustomers = orders
      .where((Order order) => order.balance > 0)
      .map((Order order) => order.customerId)
      .toSet()
      .length;

  return TodayStats(
    dueToday: due.length,
    deliveredToday: delivered,
    toGo: due.length - delivered,
    ready: orders
        .where(
          (Order order) =>
              notDelivered(order) && order.status == OrderStatus.ready,
        )
        .length,
    overdue: orders
        .where(
          (Order order) =>
              notDelivered(order) &&
              order.hasDeliveryDate &&
              dateOnly(order.deliveryDate).compareTo(today) < 0,
        )
        .length,
    toCollect: collect,
    dueCustomers: dueCustomers,
  );
}

/// Pieces due on one of the next seven days.
class DayWorkload {
  const DayWorkload({
    required this.index,
    required this.date,
    required this.pieces,
    required this.isToday,
    required this.isBusiest,
  });

  final int index;
  final DateTime date;
  final int pieces;
  final bool isToday;
  final bool isBusiest;
}

class WeekWorkload {
  const WeekWorkload({
    required this.days,
    required this.totalPieces,
    required this.busiestIndex,
    required this.busiestPieces,
    required this.isBusy,
  });

  final List<DayWorkload> days;
  final int totalPieces;
  final int busiestIndex;
  final int busiestPieces;
  final bool isBusy;
}

WeekWorkload weekWorkload(
  List<Order> orders,
  DateTime now, {
  int threshold = busyThreshold,
}) {
  final DateTime today = dateOnly(now);
  final List<DateTime> dates = <DateTime>[
    for (int index = 0; index < 7; index++) today.add(Duration(days: index)),
  ];
  final List<int> pieces = List<int>.filled(7, 0);

  final int overduePieces = orders
      .where(
        (Order order) =>
            order.status != OrderStatus.delivered &&
            order.hasDeliveryDate &&
            dateOnly(order.deliveryDate).compareTo(today) < 0,
      )
      .fold<int>(0, (int sum, Order order) => sum + order.quantity);
  pieces[0] += overduePieces;

  for (final Order order in orders) {
    if (order.status == OrderStatus.delivered || !order.hasDeliveryDate) {
      continue;
    }
    final int difference = dateOnly(order.deliveryDate)
        .difference(today)
        .inDays;
    if (difference >= 0 && difference < 7) {
      pieces[difference] += order.quantity;
    }
  }

  int busiest = 0;
  for (int index = 1; index < 7; index++) {
    if (pieces[index] > pieces[busiest]) busiest = index;
  }

  final List<DayWorkload> days = <DayWorkload>[
    for (int index = 0; index < 7; index++)
      DayWorkload(
        index: index,
        date: dates[index],
        pieces: pieces[index],
        isToday: index == 0,
        isBusiest: index == busiest && pieces[busiest] > 0,
      ),
  ];

  return WeekWorkload(
    days: days,
    totalPieces: pieces.fold<int>(0, (int sum, int value) => sum + value),
    busiestIndex: busiest,
    busiestPieces: pieces[busiest],
    isBusy: pieces[busiest] >= threshold,
  );
}

/// One ready order and its age in calendar days.
class ReadyRow {
  const ReadyRow({required this.order, required this.daysSince});

  final Order order;
  final int daysSince;
}

List<ReadyRow> readyList(List<Order> orders, DateTime now, {int limit = 3}) {
  final DateTime today = dateOnly(now);
  final List<Order> ready =
      orders
          .where(
            (Order order) =>
                order.status == OrderStatus.ready &&
                order.status != OrderStatus.delivered,
          )
          .toList()
        ..sort((Order a, Order b) {
          final DateTime aDate = a.statusChangedAt ?? a.createdAt;
          final DateTime bDate = b.statusChangedAt ?? b.createdAt;
          return aDate.compareTo(bDate);
        });

  return ready
      .take(limit)
      .map(
        (Order order) => ReadyRow(
          order: order,
          daysSince: dateOnly(today)
              .difference(dateOnly(order.statusChangedAt ?? order.createdAt))
              .inDays,
        ),
      )
      .toList();
}

class DueSoonResult {
  const DueSoonResult({required this.orders, required this.total});

  final List<Order> orders;
  final int total;
}

DueSoonResult dueSoonList(List<Order> orders, DateTime now, {int limit = 3}) {
  final List<Order> active =
      orders
          .where((Order order) => order.status != OrderStatus.delivered)
          .toList()
        ..sort((Order a, Order b) {
          if (a.hasDeliveryDate != b.hasDeliveryDate) {
            return a.hasDeliveryDate ? -1 : 1;
          }
          return dateOnly(a.deliveryDate).compareTo(dateOnly(b.deliveryDate));
        });

  return DueSoonResult(
    orders: active.take(limit).toList(),
    total: active.length,
  );
}

int daysUntil(Order order, DateTime now) =>
    dateOnly(order.deliveryDate).difference(dateOnly(now)).inDays;

/// Customer balance used by the Money to collect section.
class TopDue {
  const TopDue({
    required this.customerId,
    required this.name,
    required this.amount,
  });

  final int customerId;
  final String name;
  final double amount;
}

class TopDuesResult {
  const TopDuesResult({required this.customers, required this.total});

  final List<TopDue> customers;
  final int total;
}

TopDuesResult topDues(List<Order> orders, {int limit = 3}) {
  final Map<int, TopDue> dues = <int, TopDue>{};
  for (final Order order in orders) {
    if (order.balance <= 0) continue;
    final TopDue current =
        dues[order.customerId] ??
        TopDue(
          customerId: order.customerId,
          name: order.customerName ?? '',
          amount: 0,
        );
    dues[order.customerId] = TopDue(
      customerId: order.customerId,
      name: current.name.isEmpty ? order.customerName ?? '' : current.name,
      amount: current.amount + order.balance,
    );
  }
  final List<TopDue> sorted = dues.values.toList()
    ..sort((TopDue a, TopDue b) => b.amount.compareTo(a.amount));
  return TopDuesResult(
    customers: sorted.take(limit).toList(),
    total: sorted.length,
  );
}

/// Payment totals for the current calendar month.
class MonthCollected {
  const MonthCollected({
    required this.monthTotal,
    required this.collectedToday,
    required this.buckets,
    required this.currentBucket,
  });

  final double monthTotal;
  final double collectedToday;
  final List<double> buckets;
  final int currentBucket;
}

MonthCollected monthCollected(List<Payment> payments, DateTime now) {
  final List<double> buckets = List<double>.filled(4, 0);
  double monthTotal = 0;
  double todayTotal = 0;
  final DateTime today = dateOnly(now);

  for (final Payment payment in payments) {
    final DateTime paidOn = dateOnly(payment.paidOn);
    if (paidOn.year != now.year || paidOn.month != now.month) continue;
    monthTotal += payment.amount;
    if (paidOn.compareTo(today) == 0) todayTotal += payment.amount;
    final int index = ((paidOn.day - 1) ~/ 7).clamp(0, 3);
    buckets[index] += payment.amount;
  }

  final int currentBucket = ((today.day - 1) ~/ 7).clamp(0, 3);
  return MonthCollected(
    monthTotal: monthTotal,
    collectedToday: todayTotal,
    buckets: buckets,
    currentBucket: currentBucket,
  );
}
