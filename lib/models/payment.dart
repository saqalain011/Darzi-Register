/// One payment (khata entry) made towards an order.
///
/// Payments are the only source of truth for how much has been paid; the
/// remaining balance is always calculated, never stored.
class Payment {
  const Payment({
    this.id,
    required this.orderId,
    required this.customerId,
    required this.amount,
    required this.paidOn,
    this.note,
  });

  /// Database id. Null until the payment has been inserted.
  final int? id;
  final int orderId;
  final int customerId;
  final double amount;
  final DateTime paidOn;
  final String? note;

  /// Converts the payment into a row for the `payments` table.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'order_id': orderId,
      'customer_id': customerId,
      'amount': amount,
      'paid_on': paidOn.toIso8601String(),
      'paid_at': paidOn.toIso8601String(),
      'note': note,
    };
  }

  /// Builds a payment from a `payments` table row.
  factory Payment.fromMap(Map<String, Object?> map) {
    return Payment(
      id: map['id'] as int?,
      orderId: (map['order_id'] as num?)?.toInt() ?? 0,
      customerId: (map['customer_id'] as num?)?.toInt() ?? 0,
      amount: _asDouble(map['amount']) ?? 0,
      paidOn:
          DateTime.tryParse(
            (map['paid_at'] as String?) ?? (map['paid_on'] as String?) ?? '',
          ) ??
          DateTime.now(),
      note: map['note'] as String?,
    );
  }

  /// SQLite may return either an int or a double for a REAL column.
  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
