/// A single customer of the tailoring shop, including their measurements.
///
/// All measurement values are optional and stored as real numbers (in inches).
class Customer {
  const Customer({
    this.id,
    this.customerNo = 0,
    required this.name,
    this.phone,
    this.address,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.length,
    this.chest,
    this.waist,
    this.shoulder,
    this.sleeve,
    this.neck,
    this.shalwarLength,
    this.bottomOpening,
    this.hasOrders = false,
    this.due = 0,
  });

  /// Realistic placeholder used only to shimmer the real customer tile.
  factory Customer.fake(int index) => Customer(
    id: index + 1,
    customerNo: index + 1,
    name: <String>[
      'Abdul Rehman Khan',
      'Muhammad Awais',
      'Khursheed Ahmad',
      'Sana Mahmood',
      'Fatima Begum',
      'Zain ul Abidin',
    ][index % 6],
    phone: '0300-1234567',
    hasOrders: index.isEven,
    due: index % 3 == 0 ? 4500 : 0,
    createdAt: DateTime(2026, 1, 15),
  );

  /// Database id. Null until the customer has been inserted.
  final int? id;

  /// Paper-register style serial number, unique across customers.
  final int customerNo;

  /// Joined values used by the Customers list query.
  final bool hasOrders;
  final double due;

  final String name;
  final String? phone;
  final String? address;
  final String? notes;
  final DateTime createdAt;

  /// When the customer row was last changed. Older databases may not have it.
  final DateTime? updatedAt;

  // Measurements (nullable).
  final double? length;
  final double? chest;
  final double? waist;
  final double? shoulder;
  final double? sleeve;
  final double? neck;
  final double? shalwarLength;
  final double? bottomOpening;

  /// Converts the customer into a row for the `customers` table.
  ///
  /// The id is omitted while it is null so SQLite can auto-increment it.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'customer_no': customerNo,
      'name': name,
      'phone': phone,
      'address': address,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      'length': length,
      'chest': chest,
      'waist': waist,
      'shoulder': shoulder,
      'sleeve': sleeve,
      'neck': neck,
      'shalwar_length': shalwarLength,
      'bottom_opening': bottomOpening,
    };
  }

  /// Builds a customer from a `customers` table row.
  factory Customer.fromMap(Map<String, Object?> map) {
    return Customer(
      id: map['id'] as int?,
      customerNo: (map['customer_no'] as num?)?.toInt() ?? 0,
      hasOrders: (map['has_orders'] as num?)?.toInt() == 1,
      due: _asDouble(map['due']) ?? 0,
      name: (map['name'] as String?) ?? '',
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse((map['updated_at'] as String?) ?? ''),
      length: _asDouble(map['length']),
      chest: _asDouble(map['chest']),
      waist: _asDouble(map['waist']),
      shoulder: _asDouble(map['shoulder']),
      sleeve: _asDouble(map['sleeve']),
      neck: _asDouble(map['neck']),
      shalwarLength: _asDouble(map['shalwar_length']),
      bottomOpening: _asDouble(map['bottom_opening']),
    );
  }

  /// Returns a copy with the given fields replaced.
  Customer copyWith({
    int? id,
    int? customerNo,
    String? name,
    String? phone,
    String? address,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasOrders,
    double? due,
  }) {
    return Customer(
      id: id ?? this.id,
      customerNo: customerNo ?? this.customerNo,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      length: length,
      chest: chest,
      waist: waist,
      shoulder: shoulder,
      sleeve: sleeve,
      neck: neck,
      shalwarLength: shalwarLength,
      bottomOpening: bottomOpening,
      hasOrders: hasOrders ?? this.hasOrders,
      due: due ?? this.due,
    );
  }

  /// SQLite may return either an int or a double for a REAL column.
  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
