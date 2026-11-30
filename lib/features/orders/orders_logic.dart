import 'package:intl/intl.dart';

import '../../models/order.dart';
import '../../utils/formatters.dart';

/// Ordered groups shown by the Orders tab.
enum OrderGroupKey { overdue, today, tomorrow, thisWeek, later, delivered }

/// One group of orders with its stable key.
class OrderGroup {
  const OrderGroup({required this.key, required this.orders});

  final OrderGroupKey key;
  final List<Order> orders;
}

/// Localized words used by [dateLabel]. Defaults are English for unit tests.
class DateLabelStrings {
  const DateLabelStrings({
    this.today = 'Today',
    this.tomorrow = 'Tomorrow',
    this.daysLate = 'days late',
    this.inDays = 'In N days',
    this.noDate = 'No date',
    this.daysLateFormat,
    this.inDaysFormat,
  });

  final String today;
  final String tomorrow;
  final String daysLate;
  final String inDays;
  final String noDate;
  final String Function(int count)? daysLateFormat;
  final String Function(int count)? inDaysFormat;
}

/// Formats the short date part of a date label, e.g. `5 Dec`.
String defaultShortDate(DateTime date) => DateFormat('d MMM').format(date);

/// True when [date] falls strictly before [today] in local calendar days.
bool _isBefore(DateTime date, DateTime today) =>
    dateOnly(date).compareTo(today) < 0;

/// Groups orders into Overdue / Today / Tomorrow / This week / Later /
/// Delivered. Delivered orders are always last.
List<OrderGroup> groupOrders(List<Order> orders, DateTime now) {
  final DateTime today = dateOnly(now);
  final DateTime tomorrow = today.add(const Duration(days: 1));
  final DateTime weekEnd = today.add(const Duration(days: 7));

  final List<Order> delivered = <Order>[];
  final Map<OrderGroupKey, List<Order>> buckets = <OrderGroupKey, List<Order>>{
    for (final OrderGroupKey key in OrderGroupKey.values) key: <Order>[],
  };

  for (final Order order in orders) {
    if (order.status == OrderStatus.delivered) {
      delivered.add(order);
      continue;
    }
    if (!order.hasDeliveryDate) {
      buckets[OrderGroupKey.later]!.add(order);
      continue;
    }
    final DateTime date = dateOnly(order.deliveryDate);
    if (_isBefore(date, today)) {
      buckets[OrderGroupKey.overdue]!.add(order);
    } else if (date == today) {
      buckets[OrderGroupKey.today]!.add(order);
    } else if (date == tomorrow) {
      buckets[OrderGroupKey.tomorrow]!.add(order);
    } else if (!date.isAfter(weekEnd)) {
      buckets[OrderGroupKey.thisWeek]!.add(order);
    } else {
      buckets[OrderGroupKey.later]!.add(order);
    }
  }

  int compareActive(Order a, Order b) {
    // Orders without a date always trail dated ones inside "Later".
    if (a.hasDeliveryDate != b.hasDeliveryDate) {
      return a.hasDeliveryDate ? -1 : 1;
    }
    final int byDate = dateOnly(a.deliveryDate)
        .compareTo(dateOnly(b.deliveryDate));
    if (byDate != 0) return byDate;
    return (a.id ?? 0).compareTo(b.id ?? 0);
  }

  delivered.sort((Order a, Order b) {
    final int byDate = dateOnly(b.deliveryDate)
        .compareTo(dateOnly(a.deliveryDate));
    if (byDate != 0) return byDate;
    return (b.id ?? 0).compareTo(a.id ?? 0);
  });

  final List<OrderGroup> groups = <OrderGroup>[];
  for (final OrderGroupKey key in <OrderGroupKey>[
    OrderGroupKey.overdue,
    OrderGroupKey.today,
    OrderGroupKey.tomorrow,
    OrderGroupKey.thisWeek,
    OrderGroupKey.later,
  ]) {
    final List<Order> bucket = buckets[key]!..sort(compareActive);
    if (bucket.isNotEmpty) groups.add(OrderGroup(key: key, orders: bucket));
  }
  if (delivered.isNotEmpty) {
    groups.add(OrderGroup(key: OrderGroupKey.delivered, orders: delivered));
  }
  return groups;
}

/// Filters by status and by customer name / phone digits / order number.
List<Order> filterOrders(
  List<Order> orders,
  String? statusFilter,
  String query,
) {
  final String term = query.trim().toLowerCase();
  final String digits = term.replaceAll(RegExp(r'\D'), '');
  final String orderNumber = term.replaceAll('#', '').trim();

  return orders.where((Order order) {
    if (statusFilter != null &&
        statusFilter.isNotEmpty &&
        order.status != statusFilter) {
      return false;
    }
    if (term.isEmpty) return true;

    final bool nameMatch = (order.customerName ?? '').toLowerCase().contains(
      term,
    );
    final bool phoneMatch =
        digits.isNotEmpty &&
        (order.customerPhone ?? '')
            .replaceAll(RegExp(r'\D'), '')
            .contains(digits);
    final bool numberMatch =
        orderNumber.isNotEmpty &&
        (order.id?.toString() ?? '').contains(orderNumber);
    return nameMatch || phoneMatch || numberMatch;
  }).toList();
}

/// Counts of orders per stored status key.
Map<String, int> statusCounts(List<Order> orders) {
  final Map<String, int> counts = <String, int>{
    for (final String status in OrderStatus.values) status: 0,
  };
  for (final Order order in orders) {
    counts[order.status] = (counts[order.status] ?? 0) + 1;
  }
  return counts;
}

/// Number of orders that are not delivered.
int activeOrderCount(List<Order> orders) =>
    orders.where((Order order) => order.status != OrderStatus.delivered).length;

/// Sum of `price - paid`, including negative balances from overpayments.
double totalRemaining(List<Order> orders) =>
    orders.fold<double>(0, (double sum, Order order) => sum + order.balance);

/// Payment progress clamped to 0..1; zero-total orders have no progress.
double paymentProgress(Order order) {
  if (order.price <= 0) return 0;
  return (order.paidAmount / order.price).clamp(0, 1).toDouble();
}

/// Pure date label builder. UI callers pass localized [strings] and a locale
/// aware [shortDate] formatter.
String dateLabel(
  Order order,
  DateTime now, {
  DateLabelStrings strings = const DateLabelStrings(),
  String Function(DateTime date)? shortDate,
}) {
  if (!order.hasDeliveryDate) return strings.noDate;

  final DateTime today = dateOnly(now);
  final int days = dateOnly(order.deliveryDate).difference(today).inDays;
  final String Function(DateTime date) format = shortDate ?? defaultShortDate;

  if (order.status == OrderStatus.delivered) return format(order.deliveryDate);
  if (days < 0) {
    final int late = -days;
    return strings.daysLateFormat?.call(late) ?? '$late ${strings.daysLate}';
  }
  if (days == 0) return strings.today;
  if (days == 1) return strings.tomorrow;
  if (days <= 7) {
    return strings.inDaysFormat?.call(days) ??
        strings.inDays.replaceFirst('N', days.toString());
  }
  return format(order.deliveryDate);
}
