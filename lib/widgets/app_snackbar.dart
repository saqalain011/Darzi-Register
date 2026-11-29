import 'package:flutter/material.dart';

import '../utils/haptics.dart';

/// Floating, rounded snack bars using the active theme.
class AppSnackbar {
  const AppSnackbar._();

  static void success(BuildContext context, String message) {
    Haptics.success();
    final ColorScheme colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: colors.primary,
          content: Row(
            children: <Widget>[
              Icon(Icons.check_circle_outline, color: colors.onPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: colors.onPrimary)),
              ),
            ],
          ),
        ),
      );
  }

  static void error(BuildContext context, String message) {
    Haptics.error();
    final ColorScheme colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: colors.errorContainer,
          content: Row(
            children: <Widget>[
              Icon(Icons.error_outline, color: colors.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
