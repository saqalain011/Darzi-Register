import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// One shared card look for the whole app: soft grey-blue surface in light
/// mode, rounded corners, no border, no divider, with the shared 16dp margin.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
    this.onLongPress,
    this.verticalMargin = 8,
    this.horizontalMargin = AppSpacing.listHorizontalPadding,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double verticalMargin;
  final double horizontalMargin;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.cardRadius);

    final Widget card = Container(
      margin: EdgeInsets.symmetric(
        horizontal: horizontalMargin,
        vertical: verticalMargin,
      ),
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: radius,
      ),
      child: child,
    );

    if (onTap == null && onLongPress == null) return card;
    return InkWell(
      borderRadius: radius,
      onTap: onTap,
      onLongPress: onLongPress,
      child: card,
    );
  }
}
