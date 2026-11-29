import 'package:flutter/material.dart';

import 'app_card.dart';

/// A modal, full-screen overlay for long-running tasks (for example a restore).
///
/// Put it on top of a page with a [Stack]:
///
/// ```dart
/// Stack(
///   children: <Widget>[
///     pageContent,
///     if (isRestoring) FullScreenLoader(message: l10n.restoreInProgress),
///   ],
/// )
/// ```
///
/// The barrier blocks every tap on the page below while the task runs.
class FullScreenLoader extends StatelessWidget {
  const FullScreenLoader({super.key, required this.message});

  /// Localized message shown under the progress indicator.
  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Blocks touches on the page underneath.
        ModalBarrier(
          dismissible: false,
          color: colors.scrim.withValues(alpha: 0.6),
        ),
        Center(
          child: AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
