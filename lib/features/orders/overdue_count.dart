import 'package:flutter/foundation.dart';

import '../../db/database_helper.dart';
import '../../models/order.dart';
import '../../utils/formatters.dart';

/// Number of active orders whose delivery date is before today.
///
/// The bottom bar listens to [notifier]; call [refresh] after order writes.
class OverdueCountNotifier {
  OverdueCountNotifier._();

  static final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  static Future<void> refresh() async {
    try {
      final List<Order> orders = await DatabaseHelper.instance.getOrders();
      final DateTime today = dateOnly(DateTime.now());
      notifier.value = orders
          .where(
            (Order order) =>
                order.status != OrderStatus.delivered &&
                order.hasDeliveryDate &&
                dateOnly(order.deliveryDate).compareTo(today) < 0,
          )
          .length;
    } catch (error) {
      debugPrint('Failed to refresh overdue count: $error');
    }
  }
}
