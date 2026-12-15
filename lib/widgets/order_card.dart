import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../features/orders/orders_logic.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/order_status_colors.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'order_status_chip.dart';

/// Reusable order card used by the Orders tab and Customer Detail.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onStatusTap,
    this.showCustomer = true,
    this.now,
  });

  final Order order;
  final VoidCallback onTap;
  final VoidCallback? onStatusTap;
  final bool showCustomer;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final OrderStatusColors statusColors = OrderStatusColors.of(context);
    final (Color pillBg, Color pillFg) = statusColors.colorsFor(order.status);

    final DateTime today = dateOnly(now ?? DateTime.now());
    final bool isLate =
        order.status != OrderStatus.delivered &&
        order.hasDeliveryDate &&
        dateOnly(order.deliveryDate).compareTo(today) < 0;
    final Color dateColor = isLate
        ? statusColors.lateText
        : colors.onSurfaceVariant;

    final String garment = l10n.garmentQuantity(
      garmentTypeLabel(l10n, order.garmentType),
      formatWesternNumber(order.quantity),
    );
    final String number = '#${order.id ?? ''}';
    final String title = showCustomer ? (order.customerName ?? '') : garment;
    final String subtitle = showCustomer ? '$garment · $number' : number;

    final String dateText = dateLabel(
      order,
      now ?? DateTime.now(),
      strings: DateLabelStrings(
        today: l10n.dateToday,
        tomorrow: l10n.dateTomorrow,
        daysLate: l10n.dateDaysLate(1),
        inDays: l10n.dateInDays(1),
        noDate: l10n.noDate,
        daysLateFormat: (int count) => l10n.dateDaysLate(count),
        inDaysFormat: (int count) => l10n.dateInDays(count),
      ),
      shortDate: (DateTime date) => DateFormat(
        'd MMM',
        Localizations.localeOf(context).toLanguageTag(),
      ).format(date),
    );

    final bool fullyPaid = order.balance <= 0;
    final Widget money = fullyPaid
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(AppIcons.check, size: 14, color: statusColors.paidText),
              const SizedBox(width: 4),
              Text(
                l10n.paid,
                style: DesignTokens.rowTitle(statusColors.paidText),
              ),
            ],
          )
        : Text(
            l10n.rsDue(formatWesternNumber(order.balance)),
            style: DesignTokens.rowTitle(colors.onSurface),
          );

    final Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(color: pillBg, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            orderStatusLabel(l10n, order.status),
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 13,
              color: pillFg,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (order.status == OrderStatus.delivered) ...<Widget>[
            const SizedBox(width: 4),
            Icon(AppIcons.check, size: 12, color: pillFg),
          ],
        ],
      ),
    );

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: statusColors.iconTile,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(AppIcons.order, size: 20, color: colors.primary),
                ),
              ),
              const SizedBox(width: DesignTokens.space1 + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DesignTokens.rowTitle(colors.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignTokens.space1),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: onStatusTap != null
                      ? GestureDetector(onTap: onStatusTap, child: pill)
                      : pill,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Icon(AppIcons.calendar, size: 15, color: dateColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  dateText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DesignTokens.rowSubtitle(dateColor),
                ),
              ),
              const SizedBox(width: DesignTokens.space1),
              if (order.photoCount > 0) ...<Widget>[
                Icon(
                  AppIcons.gallery,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  formatWesternNumber(order.photoCount),
                  style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                ),
                const SizedBox(width: DesignTokens.space1),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: money,
                ),
              ),
            ],
          ),
          if (order.price > 0) ...<Widget>[
            const SizedBox(height: 10),
            Skeleton.leaf(
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(99)),
                child: Container(
                  height: 4,
                  color: statusColors.progressTrack,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: paymentProgress(order),
                    child: Container(color: colors.primary),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
