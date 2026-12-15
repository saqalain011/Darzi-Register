import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';

/// Localized label for an order status.
String orderStatusLabel(AppLocalizations l10n, String status) {
  switch (status) {
    case OrderStatus.pending:
      return l10n.statusPending;
    case OrderStatus.inProgress:
      return l10n.statusInProgress;
    case OrderStatus.ready:
      return l10n.statusReady;
    case OrderStatus.delivered:
      return l10n.statusDelivered;
    default:
      return status;
  }
}

/// Localized label for a stored garment type code.
String garmentTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case GarmentType.shalwarKameez:
      return l10n.garmentShalwarKameez;
    case GarmentType.kameez:
      return l10n.garmentKameez;
    case GarmentType.shalwar:
      return l10n.garmentShalwar;
    case GarmentType.waistcoat:
      return l10n.garmentWaistcoat;
    case GarmentType.pantShirt:
      return l10n.garmentPantShirt;
    case GarmentType.coat:
      return l10n.garmentCoat;
    case GarmentType.other:
      return l10n.garmentOther;
    default:
      return type;
  }
}

/// Small rounded chip showing the status of an order.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // All colours come from the theme, so light and dark both work.
    final (Color background, Color foreground) = switch (status) {
      OrderStatus.ready => (colors.primaryContainer, colors.onPrimaryContainer),
      OrderStatus.delivered => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      _ => (colors.tertiaryContainer, colors.onTertiaryContainer),
    };

    // The pill is one solid bone rather than a shimmering label and box.
    return Skeleton.leaf(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          orderStatusLabel(l10n, status),
          style: theme.textTheme.labelSmall?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
