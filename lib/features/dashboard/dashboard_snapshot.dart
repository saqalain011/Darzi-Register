import 'package:darzi_register/models/order.dart';

import 'dashboard_logic.dart';
import 'dashboard_repository.dart';

/// All derived dashboard values, computed once per load.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.rows,
    required this.now,
    required this.stats,
    required this.week,
    required this.ready,
    required this.dueSoon,
    required this.dues,
    required this.month,
  });

  final DashboardRows rows;
  final DateTime now;
  final TodayStats stats;
  final WeekWorkload week;
  final List<ReadyRow> ready;
  final DueSoonResult dueSoon;
  final TopDuesResult dues;
  final MonthCollected month;
}

DashboardSnapshot buildDashboardSnapshot(DashboardRows rows, DateTime now) {
  return DashboardSnapshot(
    rows: rows,
    now: now,
    stats: todayStats(rows.orders, now),
    week: weekWorkload(rows.orders, now),
    ready: readyList(rows.orders, now),
    dueSoon: dueSoonList(rows.orders, now),
    dues: topDues(rows.orders),
    month: monthCollected(rows.payments, now),
  );
}

/// Orders shown in the bottom sheet for one of the seven week days.
///
/// Today also includes overdue orders, matching the workload calculation.
List<Order> ordersForWeekDay(List<Order> orders, DateTime now, int index) {
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = today.add(Duration(days: index));

  return orders.where((Order order) {
      if (order.status == OrderStatus.delivered || !order.hasDeliveryDate) {
        return false;
      }
      final DateTime due = DateTime(
        order.deliveryDate.year,
        order.deliveryDate.month,
        order.deliveryDate.day,
      );
      if (index == 0 && due.compareTo(today) < 0) return true;
      return due.compareTo(day) == 0;
    }).toList()
    ..sort((Order a, Order b) => a.deliveryDate.compareTo(b.deliveryDate));
}
