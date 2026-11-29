import 'package:flutter/services.dart';

/// Text input helpers shared by the Add Customer wizard.
class InputFormatters {
  const InputFormatters._();
}

final RegExp _nameCharacter = RegExp(r"[\p{L} .'-]", unicode: true);

/// Keeps letters (including Urdu/Arabic script), spaces, dot, apostrophe and
/// hyphen. Digits and other symbols are silently dropped. Spaces are collapsed
/// and a leading space is never allowed.
String cleanName(String input) {
  final StringBuffer result = StringBuffer();

  for (final int rune in input.runes) {
    final String character = String.fromCharCode(rune);
    if (character == ' ') {
      if (result.isEmpty || result.toString().endsWith(' ')) continue;
      result.write(' ');
      continue;
    }
    if (_nameCharacter.hasMatch(character)) result.write(character);
  }

  return result.toString();
}

class NameInputFormatter extends TextInputFormatter {
  const NameInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String cleaned = cleanName(newValue.text);
    final int cursor = (newValue.selection.baseOffset)
        .clamp(0, newValue.text.length)
        .toInt();
    final String prefix = newValue.text.substring(0, cursor);
    final int newCursor = cleanName(prefix).length;

    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(
        offset: newCursor.clamp(0, cleaned.length).toInt(),
      ),
    );
  }
}

/// Extracts phone digits, converting a leading country code 92 to 0.
String phoneDigits(String input) {
  String digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('92') && digits.length >= 11) {
    return '0${digits.substring(2)}';
  }
  if (digits.startsWith('3') && digits.length == 10) {
    return '0$digits';
  }
  return digits;
}

/// Formats digits as 03XX-XXXXXXX (11 digits maximum).
String formatPhone(String input) {
  String digits = phoneDigits(input);
  if (digits.length > 11) digits = digits.substring(0, 11);
  if (digits.length <= 4) return digits;
  return '${digits.substring(0, 4)}-${digits.substring(4)}';
}

bool isValidPhone(String input) {
  final String digits = phoneDigits(input);
  return digits.length == 11 && digits.startsWith('03');
}

class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = newValue.text;
    final int rawCursor = (newValue.selection.baseOffset)
        .clamp(0, text.length)
        .toInt();
    final String beforeCursor = text.substring(0, rawCursor);

    String digits = phoneDigits(text);

    // Wrong first digits are ignored key-by-key (nothing changes).
    if (digits.isNotEmpty && !digits.startsWith('0')) return oldValue;
    if (digits.length >= 2 && digits[1] != '3') return oldValue;
    if (digits.length > 11) digits = digits.substring(0, 11);

    // Backspace over the dash should remove the digit before the dash too.
    final bool removedDash =
        oldValue.text.length == text.length + 1 &&
        rawCursor < oldValue.text.length &&
        oldValue.text[rawCursor] == '-';
    if (removedDash) {
      int digitIndex = phoneDigits(beforeCursor).length - 1;
      final List<String> parts = digits.split('');
      if (digitIndex >= 0 && digitIndex < parts.length) {
        parts.removeAt(digitIndex);
        digits = parts.join();
      }
    }

    final String formatted = formatPhone(digits);
    int digitsBefore = phoneDigits(beforeCursor).length;
    if (digitsBefore > digits.length) digitsBefore = digits.length;
    int offset = digitsBefore <= 4 ? digitsBefore : digitsBefore + 1;
    if (offset > formatted.length) offset = formatted.length;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
