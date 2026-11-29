/// Possible states of an order, stored as text in SQLite.
class OrderStatus {
  // This class only holds constants; it is never instantiated.
  const OrderStatus._();

  static const String pending = 'pending';
  static const String inProgress = 'in_progress';
  static const String ready = 'ready';
  static const String delivered = 'delivered';

  /// All statuses, in the order they normally progress.
  static const List<String> values = <String>[
    pending,
    inProgress,
    ready,
    delivered,
  ];
}

/// Garment types the shop accepts, stored as stable text codes.
///
/// The codes are stored in the database, so their labels can be localized
/// without changing saved rows.
class GarmentType {
  // This class only holds constants; it is never instantiated.
  const GarmentType._();

  static const String shalwarKameez = 'shalwar_kameez';
  static const String kameez = 'kameez';
  static const String shalwar = 'shalwar';
  static const String waistcoat = 'waistcoat';
  static const String pantShirt = 'pant_shirt';
  static const String coat = 'coat';
  static const String other = 'other';

  static const List<String> values = <String>[
    shalwarKameez,
    kameez,
    shalwar,
    waistcoat,
    pantShirt,
    coat,
    other,
  ];
}

/// One tailoring order for a customer.
///
/// The balance is never stored. It is always [price] minus [paidAmount], where
/// [paidAmount] is the sum of the order's payments.
class Order {
  const Order({
    this.id,
    required this.customerId,
    required this.garmentType,
    this.quantity = 1,
    required this.price,
    required this.deliveryDate,
    this.status = OrderStatus.pending,
    this.notes,
    required this.createdAt,
    this.customerName,
    this.paidAmount = 0,
  });

  /// Database id. Null until the order has been inserted.
  final int? id;
  final int customerId;
  final String garmentType;
  final int quantity;

  /// Total price of the order (not per garment).
  final double price;
  final DateTime deliveryDate;
  final String status;
  final String? notes;
  final DateTime createdAt;

  /// Joined from the `customers` table when the order is read with a join.
  final String? customerName;

  /// Sum of all payments for this order (0 when not loaded).
  final double paidAmount;

  /// What the customer still owes for this order (baqaya).
  double get balance => price - paidAmount;

  /// Converts the order into a row for the `orders` table.
  ///
  /// Joined-only values such as [customerName] and [paidAmount] are skipped.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'customer_id': customerId,
      'garment_type': garmentType,
      'quantity': quantity,
      'price': price,
      'delivery_date': deliveryDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Builds an order from an `orders` table row, including the optional
  /// `customer_name` and `paid_amount` columns added by joined queries.
  factory Order.fromMap(Map<String, Object?> map) {
    return Order(
      id: map['id'] as int?,
      customerId: (map['customer_id'] as num?)?.toInt() ?? 0,
      garmentType: (map['garment_type'] as String?) ?? GarmentType.other,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      price: _asDouble(map['price']) ?? 0,
      deliveryDate:
          DateTime.tryParse((map['delivery_date'] as String?) ?? '') ??
          DateTime.now(),
      status: (map['status'] as String?) ?? OrderStatus.pending,
      notes: map['notes'] as String?,
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
      customerName: map['customer_name'] as String?,
      paidAmount: _asDouble(map['paid_amount']) ?? 0,
    );
  }

  /// Returns a copy with the given fields replaced.
  Order copyWith({
    int? id,
    int? customerId,
    String? garmentType,
    int? quantity,
    double? price,
    DateTime? deliveryDate,
    String? status,
    String? notes,
    DateTime? createdAt,
    String? customerName,
    double? paidAmount,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      garmentType: garmentType ?? this.garmentType,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      customerName: customerName ?? this.customerName,
      paidAmount: paidAmount ?? this.paidAmount,
    );
  }

  /// SQLite may return either an int or a double for a REAL column.
  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
