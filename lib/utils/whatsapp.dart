import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/app_snackbar.dart';
import 'input_formatters.dart';

/// Converts a Pakistani mobile number into the `wa.me` country format.
String normalizePkPhone(String phone) {
  final String digits = phoneDigits(phone);
  if (digits.startsWith('03') && digits.length >= 10) {
    return '92${digits.substring(1)}';
  }
  return digits;
}

/// Builds a `https://wa.me/...` URI with a URL-encoded message.
Uri buildWhatsAppUri(String phone, String text) {
  final String number = normalizePkPhone(phone);
  if (text.isEmpty) return Uri.parse('https://wa.me/$number');
  return Uri.https('wa.me', '/$number', <String, String>{'text': text});
}

/// Opens WhatsApp, showing a friendly error when no app can handle the link.
Future<void> openWhatsApp(
  BuildContext context,
  String phone,
  String text,
) async {
  if (phoneDigits(phone).isEmpty) return;
  final Uri uri = buildWhatsAppUri(phone, text);
  try {
    final bool opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened) throw StateError('No app found for $uri');
  } catch (error) {
    debugPrint('Failed to launch $uri: $error');
    if (context.mounted) {
      AppSnackbar.error(context, AppLocalizations.of(context).launchFailed);
    }
  }
}
