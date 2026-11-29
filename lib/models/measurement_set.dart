import 'dart:convert';

/// Stable garment codes used by measurement sets.
///
/// These are different from the order garment types: an order can be a
/// combined "shalwar kameez", while measurements are stored per garment.
class MeasurementGarment {
  // This class only holds constants; it is never instantiated.
  const MeasurementGarment._();

  static const String qameez = 'qameez';
  static const String shalwar = 'shalwar';
  static const String suit = 'suit';
  static const String coat = 'coat';
  static const String waistcoat = 'waistcoat';
  static const String pant = 'pant';
  static const String other = 'other';

  static const List<String> values = <String>[
    qameez,
    shalwar,
    suit,
    coat,
    waistcoat,
    pant,
    other,
  ];
}

/// One measurement set for a customer and one garment.
///
/// Numeric measurements live in [values] and style choices / feature flags
/// live in [styles]. Both maps are stored as JSON so new fields can be added
/// without changing the database schema.
class MeasurementSet {
  const MeasurementSet({
    this.id,
    required this.customerId,
    required this.garmentType,
    required this.measuredOn,
    required this.updatedAt,
    this.values = const <String, double>{},
    this.styles = const <String, Object?>{},
    this.notes,
  });

  /// Database id. Null until the set has been inserted.
  final int? id;
  final int customerId;
  final String garmentType;

  /// The day the measurements were taken (time part is ignored).
  final DateTime measuredOn;

  /// When this set was last changed.
  final DateTime updatedAt;

  /// Numeric measurements in inches or counts, keyed by catalog key.
  final Map<String, double> values;

  /// Dropdown choices (stable codes) and checkbox flags.
  final Map<String, Object?> styles;

  final String? notes;

  /// True when there is nothing worth showing for this garment.
  bool get isEmpty =>
      values.isEmpty &&
      styles.isEmpty &&
      (notes == null || notes!.trim().isEmpty);

  /// Converts the set into a row for the `measurement_sets` table.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'customer_id': customerId,
      'garment_type': garmentType,
      'measured_on': _dateOnlyString(measuredOn),
      'updated_at': updatedAt.toIso8601String(),
      'values_json': jsonEncode(values),
      'styles_json': jsonEncode(styles),
      'notes': notes,
    };
  }

  /// Builds a set from a `measurement_sets` table row.
  factory MeasurementSet.fromMap(Map<String, Object?> map) {
    return MeasurementSet(
      id: (map['id'] as num?)?.toInt(),
      customerId: (map['customer_id'] as num?)?.toInt() ?? 0,
      garmentType: (map['garment_type'] as String?) ?? MeasurementGarment.other,
      measuredOn: _parseDate(map['measured_on']) ?? DateTime.now(),
      updatedAt: _parseDate(map['updated_at']) ?? DateTime.now(),
      values: _decodeValues(map['values_json']),
      styles: _decodeStyles(map['styles_json']),
      notes: map['notes'] as String?,
    );
  }

  /// Returns a copy with the given fields replaced.
  MeasurementSet copyWith({
    int? id,
    int? customerId,
    String? garmentType,
    DateTime? measuredOn,
    DateTime? updatedAt,
    Map<String, double>? values,
    Map<String, Object?>? styles,
    String? notes,
  }) {
    return MeasurementSet(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      garmentType: garmentType ?? this.garmentType,
      measuredOn: measuredOn ?? this.measuredOn,
      updatedAt: updatedAt ?? this.updatedAt,
      values: values ?? this.values,
      styles: styles ?? this.styles,
      notes: notes ?? this.notes,
    );
  }

  /// Formats a date as `YYYY-MM-DD` (the database stores no time for it).
  static String _dateOnlyString(DateTime date) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    return day.toIso8601String().substring(0, 10);
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  /// Decodes the numeric values, ignoring anything that is not a number.
  static Map<String, double> _decodeValues(Object? value) {
    final Map<String, Object?> raw = _decodeJsonMap(value);
    final Map<String, double> result = <String, double>{};

    raw.forEach((String key, Object? item) {
      if (item is num) {
        result[key] = item.toDouble();
        return;
      }
      final double? parsed = double.tryParse('$item');
      if (parsed != null) result[key] = parsed;
    });

    return result;
  }

  /// Decodes style choices and feature flags.
  static Map<String, Object?> _decodeStyles(Object? value) {
    return _decodeJsonMap(value);
  }

  /// Accepts a JSON string, an already-decoded map, or nothing.
  static Map<String, Object?> _decodeJsonMap(Object? value) {
    if (value is Map) {
      return value.map(
        (Object? key, Object? item) =>
            MapEntry<String, Object?>(key.toString(), item),
      );
    }

    if (value is String && value.trim().isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(value);
        if (decoded is Map) {
          return decoded.map(
            (Object? key, Object? item) =>
                MapEntry<String, Object?>(key.toString(), item),
          );
        }
      } catch (_) {
        // A malformed JSON column should not break the whole screen.
      }
    }

    return <String, Object?>{};
  }
}
