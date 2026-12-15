/// One cloth/design photo attached to an order.
///
/// Only [fileName] is stored in SQLite. The absolute folder is resolved at
/// runtime from the app documents directory plus the order id, so a later
/// backup/restore on another phone keeps working.
class OrderPhoto {
  const OrderPhoto({
    this.id,
    required this.orderId,
    required this.fileName,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final int? id;
  final int orderId;

  /// File name inside `order_photos/<orderId>/`, never an absolute path.
  final String fileName;
  final int sortOrder;
  final DateTime createdAt;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'order_id': orderId,
      'file_name': fileName,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory OrderPhoto.fromMap(Map<String, Object?> map) {
    return OrderPhoto(
      id: map['id'] as int?,
      orderId: (map['order_id'] as num?)?.toInt() ?? 0,
      fileName: (map['file_name'] as String?) ?? '',
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  OrderPhoto copyWith({
    int? id,
    int? orderId,
    String? fileName,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return OrderPhoto(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      fileName: fileName ?? this.fileName,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
