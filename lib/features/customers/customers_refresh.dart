import 'package:flutter/foundation.dart';

/// Bumped whenever customers, orders or payments change so open lists reload.
class CustomersRefreshNotifier {
  CustomersRefreshNotifier._();

  static final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  static void notify() => notifier.value++;
}
