/// A single customer of the tailoring shop, including their measurements.
///
/// All measurement values are optional and stored as real numbers (in inches).
class Customer {
  const Customer({
    this.id,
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
  });

  /// Database id. Null until the customer has been inserted.
  final int? id;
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

  /// SQLite may return either an int or a double for a REAL column.
  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
