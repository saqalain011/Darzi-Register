import 'package:flutter/material.dart';

/// A filled button that shows a small spinner instead of its label while
/// [isLoading] is true and ignores taps during that time.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  /// Localized button text.
  final String label;

  /// Called when the button is tapped (ignored while loading).
  final VoidCallback? onPressed;

  /// When true the label is replaced by a small progress indicator.
  final bool isLoading;

  /// Optional icon shown before the label.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // A disabled button both ignores taps and looks busy.
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
            ),
    );
  }
}
