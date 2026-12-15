import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/app_snackbar.dart';
import 'input_formatters.dart';

/// Converts a phone number into the `wa.me` country format.
///
/// `03XXXXXXXXX` becomes `92XXXXXXXXX`; numbers already starting with `+`
/// are used as typed. Other local numbers (landlines) are not WhatsApp
/// capable and must not be passed to this function.
String normalizePkPhone(String phone) {
  final String normalized = cleanPhoneInput(phone);
  if (normalized.startsWith('+')) return normalized.replaceFirst('+', '');
  if (normalized.startsWith('03') && normalized.length >= 10) {
    return '92${normalized.substring(1)}';
  }
  return normalized;
}

/// Dialling form: `03...` becomes `+923...`, `+...` stays as typed and other
/// numbers (landlines) keep their digits.
String normalizeCallNumber(String phone) {
  final String normalized = cleanPhoneInput(phone);
  if (normalized.startsWith('03') && normalized.length >= 10) {
    return '+92${normalized.substring(1)}';
  }
  return normalized;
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
  if (!canUseWhatsApp(phone)) return;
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
