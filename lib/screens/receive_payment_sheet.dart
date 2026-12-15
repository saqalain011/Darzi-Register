import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../features/customers/customers_logic.dart';
import '../features/customers/customers_refresh.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/formatters.dart';
import '../widgets/add_payment_sheet.dart';
import '../widgets/app_card.dart';
import '../widgets/app_spacing.dart';
import '../widgets/order_card.dart';

/// Quick-action sheet: pick a customer, pick an unpaid order, record payment.
class ReceivePaymentSheet extends StatefulWidget {
  const ReceivePaymentSheet({
    super.key,
    required this.orders,
    required this.customers,
    this.savePayment,
    this.initialOrder,
  });

  final List<Order> orders;
  final List<Customer> customers;
  final Future<bool> Function(Payment payment)? savePayment;

  /// When opened from Order Detail, the customer and order are already known.
  final Order? initialOrder;

  @override
  State<ReceivePaymentSheet> createState() => _ReceivePaymentSheetState();
}

class _ReceivePaymentSheetState extends State<ReceivePaymentSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  Customer? _selected;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<bool> _save(Payment payment) async {
    final Future<bool> Function(Payment payment)? override = widget.savePayment;
    if (override != null) return override(payment);
    await DatabaseHelper.instance.addPayment(payment);
    CustomersRefreshNotifier.notify();
    return true;
  }

  Map<int, double> get _dues {
    final Map<int, double> dues = <int, double>{};
    for (final Order order in widget.orders) {
      if (order.balance <= 0) continue;
      dues[order.customerId] = (dues[order.customerId] ?? 0) + order.balance;
    }
    return dues;
  }

  List<Customer> get _visibleCustomers {
    final Map<int, double> dues = _dues;
    final CustomerFilterResult result = filterCustomers(
      widget.customers,
      _query,
    );
    final List<Customer> filtered = result.customers
        .where((Customer customer) => customer.id != null)
        .toList();
    filtered.sort((Customer a, Customer b) {
      final double aDue = dues[a.id] ?? 0;
      final double bDue = dues[b.id] ?? 0;
      if (aDue > 0 != bDue > 0) return aDue > 0 ? -1 : 1;
      if (aDue != bDue) return bDue.compareTo(aDue);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return filtered;
  }

  List<Order> _unpaidOrders(int customerId) =>
      widget.orders
          .where(
            (Order order) =>
                order.customerId == customerId && order.balance > 0,
          )
          .toList()
        ..sort((Order a, Order b) => b.balance.compareTo(a.balance));

  Future<void> _openPaymentSheet(Order order) async {
    final int? orderId = order.id;
    if (orderId == null) return;
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddPaymentSheet(
        orderId: orderId,
        customerId: order.customerId,
        remaining: order.balance,
        onSave: _save,
      ),
    );
    if (saved == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Order? initial = widget.initialOrder;
    if (initial != null && initial.id != null) {
      return AddPaymentSheet(
        orderId: initial.id!,
        customerId: initial.customerId,
        remaining: initial.balance,
        onSave: _save,
      );
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Map<int, double> dues = _dues;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.sheetRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _selected == null
                          ? l10n.receivePaymentAction
                          : _selected!.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_selected != null)
                    IconButton(
                      tooltip: l10n.clearSearch,
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => setState(() => _selected = null),
                    ),
                ],
              ),
              if (_selected == null) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (String value) =>
                        setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      hintText: l10n.searchCustomersNewHint,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Flexible(
                child: _selected == null
                    ? _customerList(l10n, colors, dues)
                    : _orderList(l10n, colors),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customerList(
    AppLocalizations l10n,
    ColorScheme colors,
    Map<int, double> dues,
  ) {
    final List<Customer> customers = _visibleCustomers;
    if (customers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          l10n.noSearchResults,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: customers.length,
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = customers[index];
        final double due = dues[customer.id] ?? 0;
        return AppCard(
          verticalMargin: 2,
          onTap: () => setState(() => _selected = customer),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  customer.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: colors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (due > 0)
                Text(
                  'Rs ${formatWesternNumber(due)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _orderList(AppLocalizations l10n, ColorScheme colors) {
    final List<Order> orders = _unpaidOrders(_selected!.id ?? -1);
    if (orders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          l10n.noPendingBalance,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: orders.length,
      itemBuilder: (BuildContext context, int index) {
        final Order order = orders[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OrderCard(
            order: order,
            showCustomer: false,
            onTap: () => _openPaymentSheet(order),
          ),
        );
      },
    );
  }
}
