import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../features/customers/customers_logic.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/order_status_colors.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import 'app_card.dart';

/// One customer row used by the Customers tab.
class CustomerTile extends StatelessWidget {
  const CustomerTile({
    super.key,
    required this.customer,
    required this.onTap,
    this.onLongPress,
  });

  final Customer customer;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final OrderStatusColors ui = OrderStatusColors.of(context);
    final double due = customer.due > 0 ? customer.due : 0;

    final Widget leading = customer.hasOrders
        ? Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ui.iconTile,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(AppIcons.order, size: 22, color: colors.primary),
            ),
          )
        : Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ui.pendingBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initialsOf(customer.name),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          );

    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: <Widget>[
          // Avatar/initials/order icon become one solid bone while shimmering.
          Skeleton.leaf(child: leading),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          customer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DesignTokens.rowTitle(colors.onSurface),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '#${customer.customerNo}',
                          maxLines: 1,
                          style: DesignTokens.rowSubtitle(
                            colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  (customer.phone == null || customer.phone!.isEmpty)
                      ? l10n.noPhone
                      : formatPhone(customer.phone!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (due > 0) ...<Widget>[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Rs ${formatWesternNumber(due)}',
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.dueShortLabel,
                  style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
