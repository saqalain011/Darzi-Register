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
    this.statusChangedAt,
    this.deliveredAt,
    this.customerName,
    this.customerPhone,
    this.paidAmount = 0,
    this.hasDeliveryDate = true,
    this.photoCount = 0,
  });

  /// Realistic placeholder used only to shimmer the real order card.
  factory Order.fake(int index, DateTime now) => Order(
    id: index + 1,
    customerId: index + 1,
    customerName: <String>[
      'Abdul Rehman Khan',
      'Muhammad Awais',
      'Khursheed Ahmad',
      'Sana Mahmood',
    ][index % 4],
    customerPhone: '0300-1234567',
    garmentType: GarmentType.shalwarKameez,
    quantity: index + 1,
    price: 4500 + index * 500,
    paidAmount: index == 0 ? 1500 : 0,
    deliveryDate: now.add(Duration(days: index + 1)),
    status: <String>[
      OrderStatus.pending,
      OrderStatus.inProgress,
      OrderStatus.ready,
      OrderStatus.delivered,
    ][index % 4],
    createdAt: now.subtract(const Duration(days: 3)),
    statusChangedAt: now.subtract(const Duration(days: 1)),
  );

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

  /// When the current status was set (nullable for legacy rows).
  final DateTime? statusChangedAt;

  /// When the order was marked delivered (nullable for legacy rows).
  final DateTime? deliveredAt;

  /// Joined from the `customers` table when the order is read with a join.
  final String? customerName;

  /// Joined phone number, used by order search.
  final String? customerPhone;

  /// False when the stored delivery date is empty or invalid.
  final bool hasDeliveryDate;

  /// Sum of all payments for this order (0 when not loaded).
  final double paidAmount;

  /// Number of cloth photos, joined from `order_photos` (0 when not loaded).
  final int photoCount;

  /// True when the order has at least one cloth photo.
  bool get hasPhotos => photoCount > 0;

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
      'delivery_date': hasDeliveryDate ? deliveryDate.toIso8601String() : '',
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'order_date': createdAt.toIso8601String(),
      'total_amount': price,
      if (deliveredAt != null) 'delivered_at': deliveredAt!.toIso8601String(),
      'status_changed_at': (statusChangedAt ?? DateTime.now())
          .toIso8601String(),
    };
  }

  /// Builds an order from an `orders` table row, including the optional
  /// `customer_name` and `paid_amount` columns added by joined queries.
  factory Order.fromMap(Map<String, Object?> map) {
    final DateTime? parsedDeliveryDate = DateTime.tryParse(
      (map['delivery_date'] as String?) ?? '',
    );
    return Order(
      id: map['id'] as int?,
      customerId: (map['customer_id'] as num?)?.toInt() ?? 0,
      garmentType: (map['garment_type'] as String?) ?? GarmentType.other,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      price: _asDouble(map['price']) ?? 0,
      deliveryDate: parsedDeliveryDate ?? DateTime.now(),
      hasDeliveryDate: parsedDeliveryDate != null,
      status: (map['status'] as String?) ?? OrderStatus.pending,
      notes: map['notes'] as String?,
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
      statusChangedAt: DateTime.tryParse(
        (map['status_changed_at'] as String?) ?? '',
      ),
      deliveredAt: DateTime.tryParse((map['delivered_at'] as String?) ?? ''),
      customerName: map['customer_name'] as String?,
      customerPhone: map['customer_phone'] as String?,
      paidAmount: _asDouble(map['paid_amount']) ?? 0,
      photoCount: (map['photo_count'] as num?)?.toInt() ?? 0,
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
    DateTime? statusChangedAt,
    DateTime? deliveredAt,
    String? customerName,
    String? customerPhone,
    double? paidAmount,
    bool? hasDeliveryDate,
    int? photoCount,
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
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      paidAmount: paidAmount ?? this.paidAmount,
      hasDeliveryDate: hasDeliveryDate ?? this.hasDeliveryDate,
      photoCount: photoCount ?? this.photoCount,
    );
  }

  /// SQLite may return either an int or a double for a REAL column.
  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
