import 'dart:convert';

import 'package:darzi_register/db/measurement_migration.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildLegacyMeasurementSets', () {
    test('copies every one of the eight legacy measurements', () {
      final Map<String, Object?> row = <String, Object?>{
        'id': 7,
        'created_at': '2025-11-28T10:30:00.000',
        'length': 38.5,
        'chest': 40.0,
        'waist': 34.0,
        'shoulder': 18.0,
        'sleeve': 24.25,
        'neck': 15.0,
        'shalwar_length': 39.0,
        'bottom_opening': 14.5,
      };

      final List<MeasurementSet> sets = buildLegacyMeasurementSets(row);

      expect(sets, hasLength(2));
      final MeasurementSet qameez = sets.singleWhere(
        (MeasurementSet set) => set.garmentType == MeasurementGarment.qameez,
      );
      final MeasurementSet shalwar = sets.singleWhere(
        (MeasurementSet set) => set.garmentType == MeasurementGarment.shalwar,
      );

      // Every old value must still exist under its new key.
      final Map<String, Object?> allValues = <String, Object?>{
        ...qameez.values,
        ...shalwar.values,
      };
      expect(allValues['length'], 39.0); // shalwar overwrites qameez length
      expect(qameez.values['length'], 38.5);
      expect(qameez.values['chest'], 40.0);
      // Waist is not a form field, but the old value is still preserved.
      expect(qameez.values['waist'], isNull);
      expect(qameez.values['legacyWaist'], 34.0);
      expect(allValues['legacyWaist'], 34.0);
      expect(qameez.values['teera'], 18.0);
      expect(qameez.values['sleeve'], 24.25);
      expect(qameez.values['collarSize'], 15.0);
      expect(shalwar.values['length'], 39.0);
      expect(shalwar.values['pancha'], 14.5);

      expect(qameez.customerId, 7);
      expect(qameez.measuredOn, DateTime(2025, 11, 28));
      expect(qameez.updatedAt, DateTime(2025, 11, 28, 10, 30));
      expect(qameez.styles, isEmpty);
      expect(shalwar.customerId, 7);
    });

    test('creates only the garments that have values', () {
      final List<MeasurementSet> qameezOnly = buildLegacyMeasurementSets(
        <String, Object?>{
          'id': 1,
          'created_at': '2025-01-01T00:00:00.000',
          'length': 38,
        },
      );
      expect(qameezOnly, hasLength(1));
      expect(qameezOnly.first.garmentType, MeasurementGarment.qameez);

      final List<MeasurementSet> shalwarOnly = buildLegacyMeasurementSets(
        <String, Object?>{
          'id': 2,
          'created_at': '2025-01-01T00:00:00.000',
          'bottom_opening': 14,
        },
      );
      expect(shalwarOnly, hasLength(1));
      expect(shalwarOnly.first.garmentType, MeasurementGarment.shalwar);
    });

    test('preserves a waist-only legacy row', () {
      final List<MeasurementSet> sets = buildLegacyMeasurementSets(
        <String, Object?>{
          'id': 9,
          'created_at': '2025-01-01T00:00:00.000',
          'waist': 36,
        },
      );
      expect(sets, hasLength(1));
      expect(sets.single.values['legacyWaist'], 36.0);
    });

    test('creates nothing when there are no legacy values', () {
      final List<MeasurementSet> sets = buildLegacyMeasurementSets(
        <String, Object?>{'id': 3, 'created_at': '2025-01-01T00:00:00.000'},
      );
      expect(sets, isEmpty);
    });

    test('ignores a row without a customer id', () {
      expect(
        buildLegacyMeasurementSets(<String, Object?>{'length': 38}),
        isEmpty,
      );
    });

    test('accepts numeric values stored as text', () {
      final List<MeasurementSet> sets = buildLegacyMeasurementSets(
        <String, Object?>{
          'id': 4,
          'created_at': '2025-01-01T00:00:00.000',
          'length': '38.5',
        },
      );
      expect(sets.single.values['length'], 38.5);
    });
  });

  group('MeasurementSet JSON round-trip', () {
    test('preserves values, styles and notes', () {
      final MeasurementSet original = MeasurementSet(
        id: 5,
        customerId: 7,
        garmentType: MeasurementGarment.qameez,
        measuredOn: DateTime(2025, 11, 28),
        updatedAt: DateTime(2025, 11, 28, 12),
        values: <String, double>{'length': 38.5, 'collarSize': 4},
        styles: <String, Object?>{'collarType': 'ban', 'doublePatti': true},
        notes: 'Tight collar',
      );

      final Map<String, Object?> row = original.toMap();
      expect(jsonDecode(row['values_json'] as String)['length'], 38.5);
      expect(jsonDecode(row['styles_json'] as String)['doublePatti'], true);

      final MeasurementSet restored = MeasurementSet.fromMap(row);
      expect(restored.id, 5);
      expect(restored.customerId, 7);
      expect(restored.garmentType, MeasurementGarment.qameez);
      expect(restored.measuredOn, DateTime(2025, 11, 28));
      expect(restored.values, original.values);
      expect(restored.styles, original.styles);
      expect(restored.notes, 'Tight collar');
    });

    test('tolerates a malformed JSON column', () {
      final MeasurementSet set = MeasurementSet.fromMap(<String, Object?>{
        'id': 1,
        'customer_id': 1,
        'garment_type': 'qameez',
        'measured_on': '2025-01-01',
        'updated_at': '2025-01-01T00:00:00.000',
        'values_json': '{not json',
        'styles_json': '{not json',
      });
      expect(set.values, isEmpty);
      expect(set.styles, isEmpty);
    });
  });
}
