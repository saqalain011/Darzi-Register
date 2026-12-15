import '../../models/order.dart';
import '../../models/payment.dart';

/// Single place for every money calculation.
///
/// Balances are always derived from `total - sum(payments)` and never stored.
double paidTotal(Iterable<Payment> payments) => payments.fold<double>(
  0,
  (double sum, Payment payment) => sum + payment.amount,
);

/// Remaining balance of one order from its own payment rows.
double orderBalance(Order order, Iterable<Payment> payments) =>
    order.price - paidTotal(payments);

/// Total due across a customer's orders (uses the balances already joined
/// from the repository).
double customerDue(Iterable<Order> orders) =>
    orders.fold<double>(0, (double sum, Order order) => sum + order.balance);
