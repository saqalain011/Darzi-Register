import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../db/database_helper.dart';
import '../features/customers/customers_refresh.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/form_width.dart';
import '../widgets/full_screen_loader.dart';
import '../widgets/info_row.dart';
import '../widgets/loading_button.dart';
import '../widgets/order_status_chip.dart';
import 'add_order_screen.dart';
import 'customer_detail_screen.dart';

/// Shows one order with its customer, status control, balance and payments.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.order});

  final Order order;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;

  late Order _order;
  List<Payment> _payments = <Payment>[];
  Customer? _customer;
  bool _isLoading = true;
  bool _isUpdatingStatus = false;
  bool _isDeletingOrder = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _loadData();
  }

  /// Re-reads the order, its payments and its customer from SQLite.
  Future<void> _loadData() async {
    final int? id = _order.id;
    if (id == null) {
      // Nothing to load (e.g. an order that was never saved).
      _isLoading = false;
      return;
    }

    try {
      final Order? order = await _database.getOrderById(id);
      final List<Payment> payments = await _database.getPaymentsByOrder(id);
      final Customer? customer = await _database.getCustomer(_order.customerId);

      if (!mounted) return;
      setState(() {
        if (order != null) _order = order;
        _payments = payments;
        _customer = customer;
        _isLoading = false;
      });
    } catch (error) {
      // Keep the order passed from the list if the database is unavailable.
      debugPrint('Failed to load order: $error');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  /// Reloads the order and its payments after a payment is added.
  Future<void> _reloadOrderAndPayments() async {
    final int? id = _order.id;
    if (id == null) return;

    try {
      final Order? order = await _database.getOrderById(id);
      final List<Payment> payments = await _database.getPaymentsByOrder(id);
      if (!mounted) return;
      setState(() {
        if (order != null) _order = order;
        _payments = payments;
      });
    } catch (error) {
      debugPrint('Failed to reload order: $error');
    }
  }

  /// Changes the order status and refreshes its paid amount.
  Future<void> _changeStatus(String status) async {
    final int? id = _order.id;
    if (id == null || status == _order.status) return;

    setState(() => _isUpdatingStatus = true);
    try {
      await _database.updateOrder(_order.copyWith(status: status));
      final Order? updated = await _database.getOrderById(id);
      if (!mounted) return;
      setState(() {
        if (updated != null) _order = updated;
        _isUpdatingStatus = false;
      });
      AppSnackbar.success(context, AppLocalizations.of(context).orderUpdated);
    } catch (error) {
      debugPrint('Failed to change order status: $error');
      if (!mounted) return;
      setState(() => _isUpdatingStatus = false);
      AppSnackbar.error(
        context,
        AppLocalizations.of(context).statusUpdateFailed,
      );
    }
  }

  /// Opens the edit form, then reloads everything because the customer may
  /// have changed too.
  Future<void> _editOrder() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddOrderScreen(order: _order, customer: _customer),
      ),
    );
    if (saved == true) await _loadData();
  }

  /// Opens the customer's detail screen.
  Future<void> _openCustomer() async {
    final Customer? customer = _customer;
    if (customer == null) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customer: customer),
      ),
    );
    await _loadData();
  }

  /// Confirms and deletes the order. The full screen loader blocks the page
  /// while the cascade delete runs.
  Future<void> _deleteOrder() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteOrderTitle),
          content: Text(l10n.deleteOrderMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelButton),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: colors.error),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(l10n.deleteButton),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final int? id = _order.id;
    if (id == null) return;

    setState(() => _isDeletingOrder = true);
    try {
      await _database.deleteOrder(id);
    } catch (error) {
      debugPrint('Failed to delete order: $error');
      if (!mounted) return;
      setState(() => _isDeletingOrder = false);
      AppSnackbar.error(context, l10n.deleteOrderFailed);
      return;
    }

    if (!mounted) return;
    AppSnackbar.success(context, l10n.orderDeleted);
    Navigator.of(context).pop(true);
  }

  /// Opens the add payment sheet, then reloads the balance.
  Future<void> _openAddPayment() async {
    final int? orderId = _order.id;
    if (orderId == null) return;

    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddPaymentSheet(
        orderId: orderId,
        customerId: _order.customerId,
        remaining: _order.balance,
        onSave: _savePayment,
      ),
    );
    if (saved == true) {
      await _reloadOrderAndPayments();
      if (mounted) {
        AppSnackbar.success(context, AppLocalizations.of(context).paymentSaved);
      }
    }
  }

  Future<bool> _savePayment(Payment payment) async {
    try {
      await _database.addPayment(payment);
      CustomersRefreshNotifier.notify();
      return true;
    } catch (error) {
      debugPrint('Failed to save payment: $error');
      return false;
    }
  }

  /// Shows the delete payment dialog and returns true when it was deleted.
  Future<bool> _showDeletePaymentDialog(Payment payment) async {
    final bool? deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _DeletePaymentDialog(onDelete: () => _deletePayment(payment)),
    );
    return deleted ?? false;
  }

  Future<bool> _deletePayment(Payment payment) async {
    final int? id = payment.id;
    if (id == null) return false;

    try {
      await _database.deletePayment(id);
      if (mounted) {
        AppSnackbar.success(
          context,
          AppLocalizations.of(context).paymentDeleted,
        );
      }
      return true;
    } catch (error) {
      debugPrint('Failed to delete payment: $error');
      return false;
    }
  }

  /// Removes a deleted payment from the visible list and adjusts the balance.
  void _removePayment(Payment payment) {
    setState(() {
      _payments = _payments
          .where((Payment item) => item.id != payment.id)
          .toList();
      _order = _order.copyWith(paidAmount: _order.paidAmount - payment.amount);
    });
  }

  Future<void> _deletePaymentWithConfirmation(Payment payment) async {
    if (await _showDeletePaymentDialog(payment)) {
      _removePayment(payment);
    }
  }

  /// Fake order used to shape the skeleton while the real row loads.
  Order get _placeholderOrder {
    return Order(
      id: 0,
      customerId: 0,
      garmentType: GarmentType.shalwarKameez,
      quantity: 2,
      price: 5000,
      deliveryDate: DateTime.now(),
      status: OrderStatus.pending,
      notes: BoneMock.paragraph,
      createdAt: DateTime.now(),
      customerName: BoneMock.fullName,
      paidAmount: 1500,
    );
  }

  /// Fake payments used to shape the skeleton while the real rows load.
  List<Payment> get _placeholderPayments {
    return <Payment>[
      Payment(
        id: -1,
        orderId: 0,
        customerId: 0,
        amount: 1000,
        paidOn: DateTime.now(),
        note: BoneMock.words(2),
      ),
      Payment(
        id: -2,
        orderId: 0,
        customerId: 0,
        amount: 500,
        paidOn: DateTime.now(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // While loading, the normal layout is filled with fake data and
    // skeletonized, so the skeleton always matches the real screen.
    final Order order = _isLoading ? _placeholderOrder : _order;
    final List<Payment> payments = _isLoading
        ? _placeholderPayments
        : _payments;

    final Widget page = Scaffold(
      appBar: AppBar(
        title: Text(
          order.id == null
              ? l10n.orderDetailsTitle
              : '${l10n.orderDetailsTitle} #${order.id}',
        ),
        actions: <Widget>[
          IconButton(
            onPressed: _isLoading ? null : _editOrder,
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.editButton,
          ),
          IconButton(
            onPressed: _isLoading ? null : _deleteOrder,
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.deleteButton,
            color: colors.error,
          ),
        ],
      ),
      body: Skeletonizer(
        enabled: _isLoading,
        // Theme colours keep the shimmer correct in light and dark mode.
        effect: ShimmerEffect(
          baseColor: colors.surfaceContainerHighest,
          highlightColor: colors.surfaceContainerLow,
        ),
        child: ListWidth(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: <Widget>[
              _buildCustomerCard(context, order, l10n),
              const SizedBox(height: 12),
              _buildOrderCard(context, order, l10n),
              const SizedBox(height: 12),
              _buildStatusCard(context, order, l10n),
              const SizedBox(height: 12),
              _buildBalanceCard(context, order, l10n),
              const SizedBox(height: 12),
              _buildPaymentsCard(context, order, payments, l10n),
            ],
          ),
        ),
      ),
    );

    return Stack(
      children: <Widget>[
        page,
        // Blocks the whole page while the order and its payments are deleted.
        if (_isDeletingOrder) FullScreenLoader(message: l10n.deletingOrder),
      ],
    );
  }

  /// Customer card; tapping it opens the customer's detail screen.
  Widget _buildCustomerCard(
    BuildContext context,
    Order order,
    AppLocalizations l10n,
  ) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final String name = _customer?.name ?? order.customerName ?? '';
    final String? phone = _customer?.phone == null
        ? null
        : formatPhone(_customer!.phone!);

    return AppCard(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: const Icon(Icons.person_outline),
        ),
        title: Text(name),
        subtitle: (phone == null || phone.isEmpty)
            ? Text(l10n.customerLabel)
            : Text(phone),
        trailing: _customer == null
            ? null
            : Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                color: colors.onSurfaceVariant,
              ),
        onTap: _isLoading || _customer == null ? null : _openCustomer,
      ),
    );
  }

  /// Garment, quantity, price, delivery date and notes.
  Widget _buildOrderCard(
    BuildContext context,
    Order order,
    AppLocalizations l10n,
  ) {
    final ThemeData theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.orderInfoSection, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          InfoRow(
            label: l10n.garmentTypeLabel,
            value: garmentTypeLabel(l10n, order.garmentType),
          ),
          InfoRow(
            label: l10n.quantityLabel,
            value: formatNumber(context, order.quantity),
          ),
          InfoRow(
            label: l10n.priceLabel,
            value: formatNumber(context, order.price),
          ),
          InfoRow(
            label: l10n.deliveryDateLabel,
            value: formatMediumDate(context, order.deliveryDate),
          ),
          if (order.notes != null && order.notes!.isNotEmpty)
            InfoRow(label: l10n.notesLabel, value: order.notes!),
        ],
      ),
    );
  }

  /// Clear status control: Pending, Ready or Delivered.
  Widget _buildStatusCard(
    BuildContext context,
    Order order,
    AppLocalizations l10n,
  ) {
    final ThemeData theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.statusLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: OrderStatus.values.map((String status) {
              return ChoiceChip(
                label: Text(orderStatusLabel(l10n, status)),
                selected: order.status == status,
                onSelected: _isLoading || _isUpdatingStatus
                    ? null
                    : (bool selected) {
                        if (selected) _changeStatus(status);
                      },
              );
            }).toList(),
          ),
          if (_isUpdatingStatus) ...<Widget>[
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }

  /// Price, paid and remaining (baqaya).
  Widget _buildBalanceCard(
    BuildContext context,
    Order order,
    AppLocalizations l10n,
  ) {
    final ThemeData theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.balanceLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          InfoRow(
            label: l10n.priceLabel,
            value: formatNumber(context, order.price),
          ),
          InfoRow(
            label: l10n.paidLabel,
            value: formatNumber(context, order.paidAmount),
          ),
          InfoRow(
            label: l10n.remainingLabel,
            value: formatNumber(context, order.balance),
          ),
        ],
      ),
    );
  }

  /// Payments list with swipe/long-press delete and the Add Payment button.
  Widget _buildPaymentsCard(
    BuildContext context,
    Order order,
    List<Payment> payments,
    AppLocalizations l10n,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.paymentsSection, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (payments.isEmpty)
            Text(
              l10n.noPayments,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else
            ...payments.map(
              (Payment payment) => _buildPaymentTile(context, payment, l10n),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: (_isLoading || order.balance <= 0)
                  ? null
                  : _openAddPayment,
              icon: const Icon(Icons.add),
              label: Text(l10n.addPaymentButton),
            ),
          ),
        ],
      ),
    );
  }

  /// One payment row; swipe or long-press deletes it after confirmation.
  Widget _buildPaymentTile(
    BuildContext context,
    Payment payment,
    AppLocalizations l10n,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String date = formatShortDate(context, payment.paidOn);
    final String subtitle = (payment.note == null || payment.note!.isEmpty)
        ? date
        : '$date • ${payment.note}';

    return Dismissible(
      key: ValueKey<int?>(payment.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.errorContainer,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.listHorizontalPadding,
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      // The dialog deletes the row, so onDismissed only updates the list.
      confirmDismiss: (_) => _showDeletePaymentDialog(payment),
      onDismissed: (_) => _removePayment(payment),
      child: AppCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            formatNumber(context, payment.amount),
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(subtitle),
          onLongPress: () => _deletePaymentWithConfirmation(payment),
        ),
      ),
    );
  }
}

/// Confirmation dialog that shows a spinner on the Delete button while the
/// payment is being removed from the database.
class _DeletePaymentDialog extends StatefulWidget {
  const _DeletePaymentDialog({required this.onDelete});

  /// Performs the delete and returns true on success.
  final Future<bool> Function() onDelete;

  @override
  State<_DeletePaymentDialog> createState() => _DeletePaymentDialogState();
}

class _DeletePaymentDialogState extends State<_DeletePaymentDialog> {
  bool _isDeleting = false;

  Future<void> _delete() async {
    setState(() => _isDeleting = true);
    final bool deleted = await widget.onDelete();
    if (!mounted) return;

    if (deleted) {
      Navigator.of(context).pop(true);
      return;
    }

    // Failed: stop the spinner, keep the dialog open and tell the user.
    setState(() => _isDeleting = false);
    final AppLocalizations l10n = AppLocalizations.of(context);
    AppSnackbar.error(context, l10n.deletePaymentFailed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.deletePaymentTitle),
      content: Text(l10n.deletePaymentMessage),
      actions: <Widget>[
        TextButton(
          onPressed: _isDeleting
              ? null
              : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.error),
          onPressed: _isDeleting ? null : _delete,
          child: _isDeleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.deleteButton),
        ),
      ],
    );
  }
}

/// Bottom sheet used to record one payment.
class _AddPaymentSheet extends StatefulWidget {
  const _AddPaymentSheet({
    required this.orderId,
    required this.customerId,
    required this.remaining,
    required this.onSave,
  });

  final int orderId;
  final int customerId;
  final double remaining;
  final Future<bool> Function(Payment payment) onSave;

  @override
  State<_AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends State<_AddPaymentSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late DateTime _paidOn;
  bool _isSaving = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    _paidOn = dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static String? _valueOrNull(String text) {
    final String value = text.trim();
    return value.isEmpty ? null : value;
  }

  /// Opens the calendar and stores the payment date.
  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paidOn,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;

    setState(() => _paidOn = dateOnly(picked));
    field.didChange(_paidOn);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final double amount = double.tryParse(_amountController.text.trim()) ?? 0;
    setState(() {
      _isSaving = true;
      _saveFailed = false;
    });

    final bool saved = await widget.onSave(
      Payment(
        orderId: widget.orderId,
        customerId: widget.customerId,
        amount: amount,
        paidOn: _paidOn,
        note: _valueOrNull(_noteController.text),
      ),
    );
    if (!mounted) return;

    if (saved) {
      Navigator.of(context).pop(true);
      return;
    }

    // Failed: keep the sheet open and report the error.
    setState(() {
      _isSaving = false;
      _saveFailed = true;
    });
    AppSnackbar.error(context, AppLocalizations.of(context).savePaymentFailed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      // Do not close the sheet with the back button while saving.
      canPop: !_isSaving,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Form(
            key: _formKey,
            child: FormWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AbsorbPointer(
                    absorbing: _isSaving,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l10n.addPaymentButton,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.remainingLabel}: '
                          '${formatNumber(context, widget.remaining)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _amountController,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.paymentAmountLabel,
                          ),
                          validator: (String? value) {
                            final double? amount = double.tryParse(
                              value?.trim() ?? '',
                            );
                            if (amount == null || amount <= 0) {
                              return l10n.amountRequired;
                            }
                            if (amount > widget.remaining) {
                              return l10n.amountTooHigh;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        FormField<DateTime>(
                          initialValue: _paidOn,
                          builder: (FormFieldState<DateTime> field) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: _isSaving ? null : () => _pickDate(field),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: l10n.paymentDateLabel,

                                  suffixIcon: const Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                ),
                                child: Text(formatMediumDate(context, _paidOn)),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _noteController,
                          minLines: 1,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: l10n.paymentNoteLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_saveFailed) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      l10n.savePaymentFailed,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Compact centered save button.
                  Center(
                    child: SizedBox(
                      width: 140,
                      height: 48,
                      child: LoadingButton(
                        label: l10n.saveButton,
                        icon: Icons.save_outlined,
                        isLoading: _isSaving,
                        onPressed: _save,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
