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

/// Strips spaces, dashes, brackets and other punctuation from a phone number.
///
/// A leading `+` is preserved for international numbers. Legacy Pakistani
/// input (`923...` or a bare 10-digit `3...`) is converted to the stored
/// `03...` form so existing rows keep working.
String cleanPhoneInput(String input) {
  final String trimmed = input.trim();
  final bool international = trimmed.startsWith('+');
  String digits = trimmed.replaceAll(RegExp(r'\D'), '');

  if (!international) {
    if (digits.startsWith('92') && digits.length >= 11) {
      digits = '0${digits.substring(2)}';
    } else if (digits.startsWith('3') && digits.length == 10) {
      digits = '0$digits';
    }
  }

  final bool pk = digits.startsWith('03');
  final int maxDigits = pk ? 11 : 15;
  if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
  return international ? '+$digits' : digits;
}

/// Storage form: plain digits, with an optional leading `+` for international
/// numbers. No dashes or spaces are ever written to the database.
String phoneDigits(String input) => cleanPhoneInput(input);

/// Display form. A `03...` number is grouped as `03XX-XXXXXXX`; all other
/// numbers are shown exactly as stored (with their optional `+`).
String formatPhone(String input) {
  final String normalized = cleanPhoneInput(input);
  if (!normalized.startsWith('03') || normalized.length <= 4) return normalized;
  return '${normalized.substring(0, 4)}-${normalized.substring(4)}';
}

/// `03` numbers must be complete; international and other numbers need
/// 7 to 15 digits.
bool isValidPhone(String input) {
  final String normalized = cleanPhoneInput(input);
  if (normalized.startsWith('03')) return normalized.length == 11;
  final String digits = normalized.replaceAll('+', '');
  return digits.length >= 7 && digits.length <= 15;
}

/// True when a number can be opened in WhatsApp: `03...` and `+...` numbers
/// only. Landlines and other local numbers get the Call button only.
bool canUseWhatsApp(String input) {
  final String normalized = cleanPhoneInput(input);
  return normalized.startsWith('03') || normalized.startsWith('+');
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

    String normalized = cleanPhoneInput(text);

    // Backspace over the dash removes the digit before the dash too.
    final bool removedDash =
        oldValue.text.length == text.length + 1 &&
        rawCursor < oldValue.text.length &&
        oldValue.text[rawCursor] == '-';
    if (removedDash) {
      final String prefixDigits = cleanPhoneInput(text.substring(0, rawCursor))
          .replaceAll('+', '');
      final int digitIndex = prefixDigits.length - 1;
      final int offsetInNormalized =
          digitIndex + (normalized.startsWith('+') ? 1 : 0);
      if (digitIndex >= 0 &&
          offsetInNormalized >= 0 &&
          offsetInNormalized < normalized.length) {
        normalized = normalized.replaceFirst(
          normalized[offsetInNormalized],
          '',
          offsetInNormalized,
        );
      }
    }

    final String formatted = formatPhone(normalized);
    final String prefix = cleanPhoneInput(text.substring(0, rawCursor));
    int offset = prefix.length;
    if (formatted.contains('-') && offset > 4) offset += 1;
    if (offset > formatted.length) offset = formatted.length;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
