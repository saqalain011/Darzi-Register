import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/grouped_card.dart';
import '../ui/design/section_label.dart';
import '../ui/design/settings_row.dart';
import '../utils/formatters.dart';
import 'loading_button.dart';
import 'order_status_chip.dart';

/// Result of the delivery sheet.
enum DeliveryAction { receiveAndDeliver, deliverOnly }

/// Bottom sheet with the four stored status keys.
Future<String?> showOrderStatusSheet(
  BuildContext context, {
  required String current,
}) async {
  return showModalBottomSheet<String>(
    context: context,
    builder: (BuildContext context) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SectionLabel(text: l10n.statusChangeTitle),
              GroupedCard(
                children: <Widget>[
                  for (final String status in OrderStatus.values)
                    SettingsRow(
                      icon: AppIcons.order,
                      title: orderStatusLabel(l10n, status),
                      trailing: status == current
                          ? Icon(
                              AppIcons.check,
                              size: DesignTokens.iconSize,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : const SizedBox.shrink(),
                      onTap: () => Navigator.of(context).pop(status),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Delivery sheet shown when a delivered order still has a balance.
Future<DeliveryAction?> showDeliverySheet({
  required BuildContext context,
  required Order order,
  required Future<bool> Function(DeliveryAction action) onConfirm,
}) async {
  final DeliveryAction? saved = await showModalBottomSheet<DeliveryAction>(
    context: context,
    builder: (BuildContext context) =>
        _DeliverySheet(order: order, onConfirm: onConfirm),
  );
  return saved;
}

class _DeliverySheet extends StatefulWidget {
  const _DeliverySheet({required this.order, required this.onConfirm});

  final Order order;
  final Future<bool> Function(DeliveryAction action) onConfirm;

  @override
  State<_DeliverySheet> createState() => _DeliverySheetState();
}

class _DeliverySheetState extends State<_DeliverySheet> {
  bool _isSaving = false;

  Future<void> _confirm(DeliveryAction action) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final bool saved = await widget.onConfirm(action);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved && mounted) Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Order order = widget.order;
    final String garment = l10n.garmentQuantity(
      garmentTypeLabel(l10n, order.garmentType),
      formatWesternNumber(order.quantity),
    );

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.deliveryTitle,
                style: DesignTokens.screenTitle(colors.onSurface),
              ),
              const SizedBox(height: DesignTokens.space2),
              _Detail(
                title: order.customerName ?? '',
                value: order.customerPhone ?? '',
              ),
              _Detail(title: '#${order.id ?? ''}', value: garment),
              const SizedBox(height: DesignTokens.space2),
              Text(
                l10n.deliveryDueAmount,
                style: DesignTokens.sectionLabel(colors.onSurfaceVariant),
              ),
              const SizedBox(height: DesignTokens.space1),
              Text(
                l10n.rsDue(formatWesternNumber(order.balance)),
                style: DesignTokens.screenTitle(colors.primary),
              ),
              const SizedBox(height: DesignTokens.space3),
              LoadingButton(
                label: l10n.receivePaymentAndDeliver,
                icon: AppIcons.check,
                isLoading: _isSaving,
                onPressed: () => _confirm(DeliveryAction.receiveAndDeliver),
              ),
              const SizedBox(height: DesignTokens.space1),
              LoadingButton(
                label: l10n.deliverOnly,
                outlined: true,
                isLoading: _isSaving,
                onPressed: () => _confirm(DeliveryAction.deliverOnly),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(title, style: DesignTokens.rowTitle(colors.onSurface)),
          ),
          const SizedBox(width: DesignTokens.space1),
          Text(value, style: DesignTokens.rowSubtitle(colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}
