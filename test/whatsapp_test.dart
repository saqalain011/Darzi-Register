import 'package:darzi_register/utils/whatsapp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizePkPhone converts 03 numbers to the wa.me country format', () {
    expect(normalizePkPhone('0300-1234567'), '923001234567');
    expect(normalizePkPhone('03 001 234 567'), '923001234567');
  });

  test('normalizePkPhone keeps numbers that are already international', () {
    expect(normalizePkPhone('+92 300 1234567'), '923001234567');
    expect(normalizeCallNumber('+966501234567'), '+966501234567');
    expect(normalizeCallNumber('03001234567'), '+923001234567');
    expect(normalizeCallNumber('0943123456'), '0943123456');
  });

  test('buildWhatsAppUri URL-encodes the message, including Urdu text', () {
    const String text = 'Assalam & ready اردو؟';
    final Uri uri = buildWhatsAppUri('03001234567', text);

    expect(uri.host, 'wa.me');
    expect(uri.path, '/923001234567');
    expect(uri.queryParameters['text'], text);
    expect(uri.toString(), contains('%'));
  });

  test('buildWhatsAppUri omits the text query when the message is empty', () {
    final Uri uri = buildWhatsAppUri('03001234567', '');
    expect(uri.query, isEmpty);
  });
}
