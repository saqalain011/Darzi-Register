import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// A filled button that shows a small spinner instead of its label while
/// [isLoading] is true and ignores taps during that time.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.outlined = false,
    this.horizontalPadding = 24,
  });

  /// Localized button text.
  final String label;

  /// Called when the button is tapped (ignored while loading).
  final VoidCallback? onPressed;

  /// When true the label is replaced by a small progress indicator.
  final bool isLoading;

  /// Optional icon shown before the label.
  final IconData? icon;

  /// Uses the outlined button style for secondary actions.
  final bool outlined;

  /// Horizontal padding of the compact pill button.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    // A disabled button both ignores taps and looks busy.
    final Widget child = isLoading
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
          );

    final ButtonStyle style = ButtonStyle(
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: horizontalPadding),
      ),
    );
    // Buttons never shimmer.
    if (outlined) {
      return Skeleton.ignore(
        child: OutlinedButton(
          style: style,
          onPressed: isLoading ? null : onPressed,
          child: child,
        ),
      );
    }
    return Skeleton.ignore(
      child: FilledButton(
        style: style,
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
    );
  }
}
