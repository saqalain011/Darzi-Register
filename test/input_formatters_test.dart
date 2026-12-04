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
    test('formats 11 digits with a dash after the fourth', () {
      expect(formatPhone('03001234567'), '0300-1234567');
      expect(phoneDigits('0300-1234567'), '03001234567');
      expect(isValidPhone('0300-1234567'), isTrue);
      expect(isValidPhone('0300-123'), isFalse);
    });

    test('paste cases are normalised', () {
      expect(formatPhone('+92 300 1234567'), '0300-1234567');
      expect(formatPhone('0300-1234567'), '0300-1234567');
    });
  });

  group('PhoneInputFormatter', () {
    const PhoneInputFormatter formatter = PhoneInputFormatter();

    test('digit by digit insertion', () {
      String text = '';
      for (final String digit in '03001234567'.split('')) {
        text = _apply(formatter, text, '$text$digit').text;
      }
      expect(text, '0300-1234567');
      expect(text.length, 12);
    });

    test('extra digits, letters and wrong prefixes are ignored', () {
      String text = '';
      for (final String digit in '03001234567'.split('')) {
        text = _apply(formatter, text, '$text$digit').text;
      }
      expect(_apply(formatter, text, '${text}8').text, text);
      expect(_apply(formatter, text, '${text}a').text, text);
      expect(_apply(formatter, '', '1').text, '');
      expect(_apply(formatter, '', '5').text, '');
      expect(_apply(formatter, '0', '05').text, '0');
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

    test('wrong first and second digits are ignored key by key', () {
      expect(_apply(formatter, '', '9').text, '');
      expect(_apply(formatter, '0', '01').text, '0');
      expect(_apply(formatter, '03', '034').text, '034');
    });

    test('pasted international and local numbers are normalised', () {
      expect(
        _apply(formatter, '', '+92 300 1234567').text,
        '0300-1234567',
      );
      expect(
        _apply(formatter, '', '0300-1234567').text,
        '0300-1234567',
      );
      expect(_apply(formatter, '', '0300-123456789').text, '0300-1234567');
    });

    test('format never exceeds 12 characters including the dash', () {
      String text = '';
      for (final String digit in '0300123456789'.split('')) {
        text = _apply(formatter, text, '$text$digit').text;
      }
      expect(text.length, 12);
      expect(text, '0300-1234567');
    });
  });
}
