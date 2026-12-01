import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../db/database_helper.dart';
import '../features/customers/customers_refresh.dart';
import '../features/orders/overdue_count.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/form_width.dart';
import '../widgets/loading_button.dart';
import '../widgets/order_form.dart';
import '../widgets/skeleton_list.dart';

/// Form used both to create a new order and to edit an existing one.
///
/// The order fields are shared with wizard step 3 via [OrderForm].
class AddOrderScreen extends StatefulWidget {
  const AddOrderScreen({super.key, this.order, this.customer});

  final Order? order;
  final Customer? customer;

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final GlobalKey<OrderFormState> _orderFormKey = GlobalKey<OrderFormState>();
  final DatabaseHelper _database = DatabaseHelper.instance;

  Customer? _selectedCustomer;
  bool _isSaving = false;

  bool get _isEditing => widget.order != null;

  @override
  void initState() {
    super.initState();
    _selectedCustomer = widget.customer;
  }

  Future<void> _pickCustomer() async {
    final Customer? picked = await showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CustomerPickerSheet(),
    );
    if (picked != null && mounted) setState(() => _selectedCustomer = picked);
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Customer? customer = _selectedCustomer;
    if (customer?.id == null) return;
    final OrderFormState? form = _orderFormKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _isSaving = true);
    final Order order = form.buildOrder(customerId: customer!.id!);

    try {
      if (_isEditing) {
        // Editing must not duplicate the original advance payment.
        await _database.updateOrder(order);
      } else {
        await _database.insertOrderWithAdvance(order, form.advance);
      }
    } catch (error) {
      debugPrint('Failed to save order: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, l10n.saveOrderFailed);
      return;
    }

    CustomersRefreshNotifier.notify();
    await OverdueCountNotifier.refresh();
    if (!mounted) return;
    AppSnackbar.success(
      context,
      _isEditing ? l10n.orderUpdated : l10n.orderSaved,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = _isEditing
        ? '${l10n.editOrderTitle} #${widget.order!.id}'
        : l10n.newOrderTitle;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: FormWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AbsorbPointer(
                  absorbing: _isSaving,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildCustomerField(l10n),
                      const SizedBox(height: 12),
                      OrderForm(
                        key: _orderFormKey,
                        initialOrder: widget.order,
                        showAdvance: !_isEditing,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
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
    );
  }

  Widget _buildCustomerField(AppLocalizations l10n) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: _isSaving ? null : _pickCustomer,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.customerLabel,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          _selectedCustomer?.name ?? l10n.selectCustomerHint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _selectedCustomer == null
              ? TextStyle(color: colors.onSurfaceVariant)
              : null,
        ),
      ),
    );
  }
}

/// Bottom sheet with a searchable list of customers.
class _CustomerPickerSheet extends StatefulWidget {
  const _CustomerPickerSheet();

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final TextEditingController _searchController = TextEditingController();

  List<Customer> _customers = <Customer>[];
  bool _isLoading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    final int requestId = ++_requestId;
    try {
      final List<Customer> customers = await _database.searchCustomers(
        _searchController.text,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _customers = customers;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load customers: $error');
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _customers = <Customer>[];
        _isLoading = false;
      });
    }
  }

  static String _initial(String name) {
    final String trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final double sheetHeight =
        (MediaQuery.sizeOf(context).height - keyboard) * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: sheetHeight,
        child: ListWidth(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.listHorizontalPadding,
                  16,
                  AppSpacing.listHorizontalPadding,
                  8,
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (_) => _loadCustomers(),
                  decoration: InputDecoration(
                    hintText: l10n.searchCustomersPickerHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: SkeletonList(
                  isLoading: _isLoading,
                  itemCount: 5,
                  itemBuilder: (BuildContext context, int index) => AppCard(
                    child: ListTile(
                      leading: const CircleAvatar(),
                      title: Text(BoneMock.name),
                      subtitle: Text(BoneMock.phone),
                    ),
                  ),
                  child: _buildList(l10n),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(AppLocalizations l10n) {
    if (_customers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.noCustomersForOrder,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _customers.length,
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = _customers[index];
        final ColorScheme colors = Theme.of(context).colorScheme;

        return AppCard(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Text(_initial(customer.name)),
            ),
            title: Text(customer.name),
            subtitle: (customer.phone == null || customer.phone!.isEmpty)
                ? null
                : Text(formatPhone(customer.phone!)),
            onTap: () => Navigator.of(context).pop(customer),
          ),
        );
      },
    );
  }
}
