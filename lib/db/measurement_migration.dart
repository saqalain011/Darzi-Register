import '../models/measurement_set.dart';

/// Builds measurement sets from one old `customers` table row.
///
/// Version 2 stored eight measurement columns directly on the customer. They
/// are copied into the new JSON-based sets without changing or deleting the
/// old columns, so no measurement can be lost.
List<MeasurementSet> buildLegacyMeasurementSets(
  Map<String, Object?> customerRow,
) {
  final int? customerId = _asInt(customerRow['id']);
  if (customerId == null) return <MeasurementSet>[];

  final DateTime createdAt =
      _asDate(customerRow['created_at']) ?? DateTime.now();
  final DateTime measuredOn = DateTime(
    createdAt.year,
    createdAt.month,
    createdAt.day,
  );

  final Map<String, double> qameez = <String, double>{};
  final Map<String, double> shalwar = <String, double>{};

  void copy(Map<String, double> target, String key, String legacyColumn) {
    final double? value = _asDouble(customerRow[legacyColumn]);
    if (value != null) target[key] = value;
  }

  // Qameez measurements.
  copy(qameez, 'length', 'length');
  copy(qameez, 'chest', 'chest');
  // The screenshot has no waist field, so the catalog does not show one.
  // Keep the old value in a legacy JSON key so nothing is lost.
  copy(qameez, 'legacyWaist', 'waist');
  copy(qameez, 'teera', 'shoulder');
  copy(qameez, 'sleeve', 'sleeve');
  copy(qameez, 'collarSize', 'neck');

  // Shalwar measurements.
  copy(shalwar, 'length', 'shalwar_length');
  copy(shalwar, 'pancha', 'bottom_opening');

  final List<MeasurementSet> sets = <MeasurementSet>[];

  if (qameez.isNotEmpty) {
    sets.add(
      MeasurementSet(
        customerId: customerId,
        garmentType: MeasurementGarment.qameez,
        measuredOn: measuredOn,
        updatedAt: createdAt,
        values: qameez,
      ),
    );
  }

  if (shalwar.isNotEmpty) {
    sets.add(
      MeasurementSet(
        customerId: customerId,
        garmentType: MeasurementGarment.shalwar,
        measuredOn: measuredOn,
        updatedAt: createdAt,
        values: shalwar,
      ),
    );
  }

  return sets;
}

/// SQLite may return either an int or a double for an integer column.
int? _asInt(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

/// SQLite may return either an int or a double for a REAL column.
double? _asDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime? _asDate(Object? value) {
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
