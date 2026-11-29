import 'package:darzi_register/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatMeasurementText', () {
    test('shows quarters as mixed fractions', () {
      expect(formatMeasurementText(15.5), '15 1/2');
      expect(formatMeasurementText(2.25), '2 1/4');
      expect(formatMeasurementText(38.75), '38 3/4');
    });

    test('drops the fraction for whole numbers', () {
      expect(formatMeasurementText(38), '38');
      expect(formatMeasurementText(0), '0');
    });

    test('shows a fraction without a leading zero', () {
      expect(formatMeasurementText(0.5), '1/2');
      expect(formatMeasurementText(0.25), '1/4');
    });

    test('supports eighths when requested', () {
      expect(formatMeasurementText(38.125, step: 0.125), '38 1/8');
      expect(formatMeasurementText(38.375, step: 0.125), '38 3/8');
      // The same value rounded to quarters becomes one quarter.
      expect(formatMeasurementText(38.125, step: 0.25), '38 1/4');
    });

    test('adds a unit and handles null', () {
      expect(formatMeasurementText(15.5, unit: 'in'), '15 1/2 in');
      expect(formatMeasurementText(null), '—');
    });
  });

  group('roundToStep', () {
    test('rounds to the nearest quarter', () {
      expect(roundToStep(15.6), 15.5);
      expect(roundToStep(15.63), 15.75);
      expect(roundToStep(15.5), 15.5);
    });

    test('rounds to the nearest eighth', () {
      expect(roundToStep(15.12, step: 0.125), 15.125);
      expect(roundToStep(15.18, step: 0.125), 15.125);
    });
  });

  group('parseMeasurement', () {
    test('parses mixed fractions typed with a space', () {
      expect(parseMeasurement('15 1/2'), 15.5);
      expect(parseMeasurement('2 1/4'), 2.25);
    });

    test('parses Unicode fractions and decimals', () {
      expect(parseMeasurement('15½'), 15.5);
      expect(parseMeasurement('38¼'), 38.25);
      expect(parseMeasurement('15.5'), 15.5);
      expect(parseMeasurement('15,5'), 15.5);
    });

    test('parses a fraction without a whole number', () {
      expect(parseMeasurement('1/2'), 0.5);
      expect(parseMeasurement('3/4'), 0.75);
    });

    test('rejects invalid input', () {
      expect(parseMeasurement(''), isNull);
      expect(parseMeasurement('abc'), isNull);
      expect(parseMeasurement('1/0'), isNull);
    });
  });

  test('format and parse round-trip a mixed fraction', () {
    const double value = 15.5;
    expect(parseMeasurement(formatMeasurementText(value)), value);
  });
}
