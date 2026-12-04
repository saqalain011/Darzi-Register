import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../features/customers/customers_logic.dart';
import '../features/customers/customers_refresh.dart';
import '../features/customers/customers_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../services/shop_profile.dart';
import '../theme.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/customer_tile.dart';
import '../widgets/loading_button.dart';
import 'add_customer_screen.dart';
import 'customer_detail_screen.dart';

/// Customers tab with grouped list, number-aware search and no floating Add.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key, this.repository});

  final CustomersRepository? repository;

  @override
  State<CustomersScreen> createState() => CustomersScreenState();
}

class CustomersScreenState extends State<CustomersScreen> {
  late final CustomersRepository _repository;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;

  List<Customer> _customers = <Customer>[];
  String _query = '';
  bool _isLoading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? CustomersRepository();
    CustomersRefreshNotifier.notifier.addListener(_onDataChanged);
    _loadCustomers();
  }

  @override
  void dispose() {
    CustomersRefreshNotifier.notifier.removeListener(_onDataChanged);
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) _loadCustomers();
  }

  /// Reloads the list; the shop title listens to ShopProfileStore.notifier.
  Future<void> reload() => _loadCustomers();

  /// Focuses the search field when the dashboard asks to find a customer.
  void focusSearch() {
    if (!mounted) return;
    _searchFocusNode.requestFocus();
  }

  Future<void> _loadCustomers() async {
    final int requestId = ++_requestId;
    final DateTime started = DateTime.now();
    if (mounted) setState(() => _isLoading = true);
    try {
      final List<Customer> customers = await _repository.fetchAll();
      final Duration elapsed = DateTime.now().difference(started);
      if (elapsed < const Duration(milliseconds: 400)) {
        await Future<void>.delayed(const Duration(milliseconds: 400) - elapsed);
      }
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

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _openDetail(Customer customer) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customer: customer),
      ),
    );
    await _loadCustomers();
  }

  Future<void> _openAddCustomer() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddCustomerScreen()),
    );
    if (saved == true) await _loadCustomers();
  }

  Future<bool> _showDeleteDialog(Customer customer) async {
    final bool? deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) =>
          _DeleteCustomerDialog(onDelete: () => _deleteCustomer(customer)),
    );
    return deleted ?? false;
  }

  Future<bool> _deleteCustomer(Customer customer) async {
    final int? id = customer.id;
    if (id == null) return false;
    try {
      await _repository.delete(id);
      CustomersRefreshNotifier.notify();
      if (mounted) {
        AppSnackbar.success(
          context,
          AppLocalizations.of(context).customerDeleted,
        );
      }
      return true;
    } catch (error) {
      debugPrint('Failed to delete customer: $error');
      return false;
    }
  }

  Future<void> _deleteWithConfirmation(Customer customer) async {
    if (await _showDeleteDialog(customer)) await _loadCustomers();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final CustomerFilterResult result = filterCustomers(_customers, _query);
    final List<CustomerGroup> groups = result.isNumberSearch
        ? <CustomerGroup>[]
        : groupCustomers(result.customers);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(context),
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: reload,
          child: SafeArea(
            top: true,
            bottom: false,
            child: CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.stepHeaderHorizontalPadding,
                      vertical: DesignTokens.space2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ValueListenableBuilder<ShopProfile>(
                          valueListenable: ShopProfileStore.notifier,
                          builder:
                              (
                                BuildContext context,
                                ShopProfile profile,
                                Widget? child,
                              ) {
                                return Text(
                                  profile.shopName.trim().isEmpty
                                      ? l10n.appTitle
                                      : profile.shopName.trim(),
                                  style: DesignTokens.screenTitle(
                                    colors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                );
                              },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _customers.length == 1
                              ? l10n.oneCustomer
                              : l10n.customersCount(_customers.length),
                          style: DesignTokens.rowSubtitle(
                            colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.listHorizontalPadding,
                      vertical: DesignTokens.space1,
                    ),
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.searchCustomersNewHint,
                          prefixIcon: Icon(
                            AppIcons.search,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  tooltip: l10n.clearSearch,
                                  icon: Icon(AppIcons.close),
                                  onPressed: _clearSearch,
                                )
                              : null,
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_isLoading) ...<Widget>[
                  for (int index = 0; index < 6; index++)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.listHorizontalPadding,
                          end: AppSpacing.listHorizontalPadding,
                          bottom: 8,
                        ),
                        child: Skeletonizer(
                          enabled: true,
                          child: const _CustomerSkeletonTile(),
                        ),
                      ),
                    ),
                ] else if (_customers.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      icon: AppIcons.users,
                      title: l10n.noCustomers,
                      message: l10n.noCustomersLine,
                      action: LoadingButton(
                        label: l10n.addCustomerButton,
                        icon: AppIcons.userPlus,
                        onPressed: _openAddCustomer,
                      ),
                    ),
                  )
                else if (result.customers.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      icon: AppIcons.search,
                      title: l10n.noSearchResults,
                      message: l10n.searchCustomersNewHint,
                      action: TextButton(
                        onPressed: _clearSearch,
                        child: Text(l10n.clearSearch),
                      ),
                    ),
                  )
                else if (result.isNumberSearch)
                  _customerSliver(result.customers)
                else
                  ...groups.expand<Widget>(
                    (CustomerGroup group) => <Widget>[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.listHorizontalPadding,
                            end: AppSpacing.listHorizontalPadding,
                            top: 14,
                            bottom: 6,
                          ),
                          child: Text(
                            group.letter,
                            style: DesignTokens.sectionLabel(
                              colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      _customerSliver(group.customers),
                    ],
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _customerSliver(List<Customer> customers) {
    return SliverList.builder(
      itemCount: customers.length,
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = customers[index];
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.listHorizontalPadding,
            end: AppSpacing.listHorizontalPadding,
            bottom: 8,
          ),
          child: Dismissible(
            key: ValueKey<int?>(customer.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Theme.of(context).colorScheme.errorContainer,
              alignment: AlignmentDirectional.centerEnd,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.formHorizontalPadding,
              ),
              child: Icon(
                AppIcons.delete,
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
            confirmDismiss: (_) => _showDeleteDialog(customer),
            onDismissed: (_) => _loadCustomers(),
            child: CustomerTile(
              customer: customer,
              onTap: () => _openDetail(customer),
              onLongPress: () => _deleteWithConfirmation(customer),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.space3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 56, color: colors.onSurfaceVariant),
            const SizedBox(height: DesignTokens.space2),
            Text(title, style: DesignTokens.rowTitle(colors.onSurface)),
            const SizedBox(height: DesignTokens.space1),
            Text(
              message,
              style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.space3),
            action,
          ],
        ),
      ),
    );
  }
}

class _CustomerSkeletonTile extends StatelessWidget {
  const _CustomerSkeletonTile();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AppCardSkeleton(color: colors.surfaceContainerHighest);
  }
}

class AppCardSkeleton extends StatelessWidget {
  const AppCardSkeleton({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        children: <Widget>[
          Container(width: 40, height: 40, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(height: 12, width: 120, color: color),
                const SizedBox(height: 6),
                Container(height: 10, width: 160, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Confirmation dialog with a spinner while the delete runs.
class _DeleteCustomerDialog extends StatefulWidget {
  const _DeleteCustomerDialog({required this.onDelete});

  final Future<bool> Function() onDelete;

  @override
  State<_DeleteCustomerDialog> createState() => _DeleteCustomerDialogState();
}

class _DeleteCustomerDialogState extends State<_DeleteCustomerDialog> {
  bool _isDeleting = false;

  Future<void> _delete() async {
    setState(() => _isDeleting = true);
    final bool deleted = await widget.onDelete();
    if (!mounted) return;
    if (deleted) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _isDeleting = false);
    AppSnackbar.error(context, AppLocalizations.of(context).deleteFailed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.deleteCustomerTitle),
      content: Text(l10n.deleteCustomerMessage),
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
