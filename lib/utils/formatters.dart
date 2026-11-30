import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Formats a number using the current locale's grouping and digits.
String formatNumber(BuildContext context, num value) {
  final String locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.decimalPattern(locale).format(value);
}

/// Western digits with thousands separators, regardless of the app locale.
String formatWesternNumber(num value) =>
    NumberFormat.decimalPattern('en').format(value);

/// Localized short date, for example 3/12/2026.
String formatShortDate(BuildContext context, DateTime date) {
  return MaterialLocalizations.of(context).formatShortDate(date);
}

/// Localized medium date, for example Mar 12, 2026.
String formatMediumDate(BuildContext context, DateTime date) {
  return MaterialLocalizations.of(context).formatMediumDate(date);
}

/// Drops the time part so only the calendar day is stored.
DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

/// Rounds a measurement to the nearest [step] (for example 0.25 or 0.125).
double roundToStep(double value, {double step = 0.25}) {
  if (step <= 0) return value;
  return (value / step).round() * step;
}

/// Formats a stored measurement as a mixed fraction, for example `15 1/2`.
///
/// This is the single formatter used by every screen, so `15.5` always appears
/// as `15 1/2` instead of `15.5`.
String formatMeasurement(
  BuildContext context,
  double? value, {
  double step = 0.25,
  String? unit,
}) {
  final String locale = Localizations.localeOf(context).toLanguageTag();
  return _formatMeasurement(value, step: step, unit: unit, locale: locale);
}

/// Locale-independent version of [formatMeasurement], used by tests and by
/// small widgets that only need the fraction text.
String formatMeasurementText(
  double? value, {
  double step = 0.25,
  String? unit,
}) {
  return _formatMeasurement(value, step: step, unit: unit, locale: 'en');
}

String _formatMeasurement(
  double? value, {
  required double step,
  required String locale,
  String? unit,
}) {
  if (value == null) return '—';

  final bool negative = value < 0;
  final double absolute = value.abs();
  final double rounded = roundToStep(absolute, step: step);

  // 0.25 -> 4 parts, 0.125 -> 8 parts.
  final int denominator = (1 / step).round();
  final int parts = (rounded / step).round();
  final int whole = parts ~/ denominator;
  final int remainder = parts % denominator;

  final String wholeText = NumberFormat.decimalPattern(locale).format(whole);
  final String fractionText = remainder == 0
      ? ''
      : _fractionText(remainder, denominator);

  final String number = <String>[
    if (whole != 0 || fractionText.isEmpty) wholeText,
    if (fractionText.isNotEmpty) fractionText,
  ].join(' ');

  final String signed = negative ? '-$number' : number;
  return unit == null ? signed : '$signed $unit';
}

/// Reduces a fraction, for example `2/4` -> `1/2`.
String _fractionText(int numerator, int denominator) {
  int a = numerator;
  int b = denominator;
  while (b != 0) {
    final int remainder = a % b;
    a = b;
    b = remainder;
  }
  final int divisor = a == 0 ? 1 : a;
  return '${numerator ~/ divisor}/${denominator ~/ divisor}';
}

/// Parses user input such as `15 1/2`, `15½`, `1/2` or `15.5`.
double? parseMeasurement(String text) {
  String value = text.trim();
  if (value.isEmpty) return null;

  const Map<String, String> unicodeFractions = <String, String>{
    '½': ' 1/2',
    '¼': ' 1/4',
    '¾': ' 3/4',
    '⅛': ' 1/8',
    '⅜': ' 3/8',
    '⅝': ' 5/8',
    '⅞': ' 7/8',
  };
  unicodeFractions.forEach((String symbol, String replacement) {
    value = value.replaceAll(symbol, replacement);
  });

  // Accept a decimal comma as well as a decimal point.
  value = value.replaceAll(',', '.');

  final Iterable<String> parts = value
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty);

  double total = 0;
  for (final String part in parts) {
    if (part.contains('/')) {
      final List<String> fraction = part.split('/');
      if (fraction.length != 2) return null;
      final double? numerator = double.tryParse(fraction[0]);
      final double? denominator = double.tryParse(fraction[1]);
      if (numerator == null || denominator == null || denominator == 0) {
        return null;
      }
      total += numerator / denominator;
      continue;
    }

    final double? number = double.tryParse(part);
    if (number == null) return null;
    total += number;
  }

  return total;
}
