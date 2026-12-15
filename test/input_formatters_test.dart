import 'package:darzi_register/utils/input_formatters.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingValue _apply(
  TextInputFormatter formatter,
  String oldText,
  String newText, {
  int? cursor,
}) {
  return formatter.formatEditUpdate(
    TextEditingValue(
      text: oldText,
      selection: TextSelection.collapsed(offset: oldText.length),
    ),
    TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor ?? newText.length),
    ),
  );
}

void main() {
  group('cleanName', () {
    test('ignores digits and symbols but keeps allowed characters', () {
      expect(cleanName('Ab3-c d!!'), 'Ab-c d');
      expect(cleanName('M. Ali'), 'M. Ali');
      expect(cleanName("Abdul-Rehman'O"), "Abdul-Rehman'O");
    });

    test('allows Urdu letters', () {
      expect(cleanName('احمد'), 'احمد');
      expect(cleanName('علی 3'), 'علی ');
    });

    test('removes leading spaces and collapses repeated spaces', () {
      expect(cleanName('   M.   Ali'), 'M. Ali');
      expect(cleanName('M.  Ali'), 'M. Ali');
    });
  });

  group('NameInputFormatter', () {
    const NameInputFormatter formatter = NameInputFormatter();

    test('paste with digits and symbols is cleaned', () {
      final TextEditingValue value = _apply(formatter, '', 'Ha3nif!');
      expect(value.text, 'Hanif');
    });

    test('double spaces collapse while typing', () {
      final TextEditingValue first = _apply(formatter, 'M.', 'M. ');
      final TextEditingValue second = _apply(formatter, first.text, 'M.  ');
      expect(second.text, 'M. ');
    });
  });

  group('phone formatting helpers', () {
    test('03 numbers format with a dash after the fourth digit', () {
      expect(formatPhone('03001234567'), '0300-1234567');
      expect(phoneDigits('0300-1234567'), '03001234567');
      expect(isValidPhone('0300-1234567'), isTrue);
      expect(isValidPhone('0300-123'), isFalse);
    });

    test('legacy bare 92 input still converts to the stored 03 form', () {
      expect(formatPhone('923001234567'), '0300-1234567');
      expect(phoneDigits('923001234567'), '03001234567');
    });

    test('international numbers keep their leading plus', () {
      expect(formatPhone('+92 300 1234567'), '+923001234567');
      expect(phoneDigits('+966 (50) 123-4567'), '+966501234567');
      expect(isValidPhone('+966501234567'), isTrue);
      expect(isValidPhone('+12345'), isFalse);
      // Input beyond 15 digits is capped to 15 by the formatter.
      expect(isValidPhone('+1234567890123456'), isTrue);
    });

    test('other numbers stay in free mode without grouping', () {
      expect(formatPhone('0943-123456'), '0943123456');
      expect(isValidPhone('0943123456'), isTrue);
      expect(isValidPhone('0943'), isFalse);
      expect(phoneDigits('+1234567890123456'), '+123456789012345');
    });

    test('WhatsApp capability excludes local landlines', () {
      expect(canUseWhatsApp('03001234567'), isTrue);
      expect(canUseWhatsApp('+966501234567'), isTrue);
      expect(canUseWhatsApp('0943123456'), isFalse);
    });
  });

  group('PhoneInputFormatter', () {
    const PhoneInputFormatter formatter = PhoneInputFormatter();

    test('digit by digit 03 insertion', () {
      String text = '';
      for (final String digit in '03001234567'.split('')) {
        text = _apply(formatter, text, '$text$digit').text;
      }
      expect(text, '0300-1234567');
      expect(text.length, 12);
    });

    test('03 mode ignores extra digits and letters', () {
      String text = '';
      for (final String digit in '03001234567'.split('')) {
        text = _apply(formatter, text, '$text$digit').text;
      }
      expect(_apply(formatter, text, '${text}8').text, text);
      expect(_apply(formatter, text, '${text}a').text, text);
      expect(_apply(formatter, '0300-1234567', '0300-12345678').text, text);
    });

    test('any other first digit starts free mode', () {
      expect(_apply(formatter, '', '9').text, '9');
      expect(_apply(formatter, '0', '01').text, '01');
      expect(_apply(formatter, '03', '034').text, '034');
      expect(_apply(formatter, '', '0943123456').text, '0943123456');
    });

    test('leading plus is accepted and limited to 15 digits', () {
      expect(_apply(formatter, '', '+966501234567').text, '+966501234567');
      expect(
        _apply(formatter, '', '+1234567890123456').text,
        '+123456789012345',
      );
    });

    test('paste strips spaces, dashes and brackets in both modes', () {
      expect(_apply(formatter, '', '+966 (50) 123-4567').text, '+966501234567');
      expect(_apply(formatter, '', '0300-1234567').text, '0300-1234567');
      expect(_apply(formatter, '', '0300 1234 567').text, '0300-1234567');
    });

    test('backspace over the dash removes the preceding digit', () {
      final TextEditingValue value = _apply(
        formatter,
        '0300-1234567',
        '03001234567',
        cursor: 4,
      );
      expect(value.text, '0301-234567');
      expect(value.selection.baseOffset, 4);
    });

    test('cursor in the middle keeps its position after formatting', () {
      final TextEditingValue value = _apply(
        formatter,
        '0300-123',
        '03500-123',
        cursor: 3,
      );
      expect(value.text, '0350-0123');
      expect(value.selection.baseOffset, 3);
    });
  });
}
