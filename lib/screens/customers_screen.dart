import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../db/database_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../services/shop_profile.dart';
import '../utils/haptics.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/skeleton_list.dart';
import 'customer_detail_screen.dart';

/// Shows the customer list with live search, detail navigation and deletion.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => CustomersScreenState();
}

class CustomersScreenState extends State<CustomersScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final ShopProfileStore _shopProfileStore = const ShopProfileStore();
  final TextEditingController _searchController = TextEditingController();

  List<Customer> _customers = <Customer>[];
  final Map<int, bool> _hasOrders = <int, bool>{};
  String _query = '';
  String _shopName = '';
  bool _isLoading = true;

  /// Used to ignore results of an older search that finishes late.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    // TODO: the shop name will come from the Google account once login exists.
    _loadShopName();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Reloads the list and the shop title. Called by MainShell after saves.
  Future<void> reload() async {
    await _loadShopName();
    await _loadCustomers();
  }

  Future<void> _loadShopName() async {
    try {
      final ShopProfile profile = await _shopProfileStore.load();
      if (mounted) setState(() => _shopName = profile.shopName);
    } catch (error) {
      debugPrint('Failed to load shop profile: $error');
    }
  }

  /// Loads all customers, or only the ones matching the current search.
  Future<void> _loadCustomers() async {
    final int requestId = ++_requestId;
    try {
      final List<Customer> customers = _query.isEmpty
          ? await _database.getAllCustomers()
          : await _database.searchCustomers(_query);

      final Map<int, bool> flags = <int, bool>{};
      for (final Customer customer in customers) {
        final int? id = customer.id;
        if (id == null) continue;
        try {
          final List<dynamic> orders = await _database.getOrdersByCustomer(id);
          flags[id] = orders.isNotEmpty;
        } catch (error) {
          debugPrint('Failed to check orders for customer $id: $error');
          flags[id] = false;
        }
      }

      // A newer search may have started while this one was running.
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _customers = customers;
        _hasOrders
          ..clear()
          ..addAll(flags);
        _isLoading = false;
      });
    } catch (error) {
      // Keep the screen usable if the database cannot be opened.
      debugPrint('Failed to load customers: $error');
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _customers = <Customer>[];
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _query = value.trim();
    _loadCustomers();
  }

  /// Opens the detail screen, then refreshes in case the customer was edited.
  Future<void> _openDetail(Customer customer) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customer: customer),
      ),
    );
    await _loadCustomers();
  }

  /// Shows the delete dialog and returns true when the customer was deleted.
  Future<bool> _showDeleteDialog(Customer customer) async {
    final bool? deleted = await showDialog<bool>(
      context: context,
      // The dialog itself handles cancelling; tapping outside does nothing.
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return _DeleteCustomerDialog(onDelete: () => _deleteCustomer(customer));
      },
    );
    return deleted ?? false;
  }

  /// Deletes the customer from SQLite. Returns true on success.
  Future<bool> _deleteCustomer(Customer customer) async {
    final int? id = customer.id;
    if (id == null) return false;

    try {
      await _database.deleteCustomer(id);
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

  /// Removes the customer from the visible list after a successful delete.
  void _removeCustomer(Customer customer) {
    setState(() {
      _customers = _customers
          .where((Customer item) => item.id != customer.id)
          .toList();
    });
  }

  /// Long-press flow: confirm, delete, then update the list.
  Future<void> _deleteWithConfirmation(Customer customer) async {
    if (await _showDeleteDialog(customer)) {
      _removeCustomer(customer);
    }
  }

  /// First letter of the customer's name, used in the avatar circle.
  static String _initial(String name) {
    final String trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_shopName.isEmpty ? l10n.appTitle : _shopName),
      ),
      body: ListWidth(
        child: Column(
          children: <Widget>[
            // Live search field.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.listHorizontalPadding,
                vertical: 8,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchCustomersHint,
                  prefixIcon: const Icon(Icons.search),

                  isDense: true,
                ),
              ),
            ),
            Expanded(child: _buildList(l10n)),
          ],
        ),
      ),
    );
  }

  /// Skeleton while loading, then the real content.
  Widget _buildList(AppLocalizations l10n) {
    return SkeletonList(
      isLoading: _isLoading,
      itemCount: 6,
      itemBuilder: _buildSkeletonTile,
      child: _buildContent(l10n),
    );
  }

  /// One dummy list tile used to shape the skeleton.
  Widget _buildSkeletonTile(BuildContext context, int index) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AppCard(
      child: Row(
        children: <Widget>[
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Text(BoneMock.chars(1)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(BoneMock.name),
                const SizedBox(height: 4),
                Text(BoneMock.phone),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The real list, or the empty state.
  Widget _buildContent(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    if (_customers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.people_outline,
                size: 64,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                _query.isEmpty ? l10n.noCustomers : l10n.noSearchResults,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _customers.length,
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = _customers[index];
        final bool showOrderIcon =
            customer.id != null && (_hasOrders[customer.id] ?? false);

        return Dismissible(
          key: ValueKey<int?>(customer.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: colors.errorContainer,
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.formHorizontalPadding,
            ),
            child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
          ),
          // The dialog deletes the row, so no delete happens in onDismissed.
          confirmDismiss: (_) => _showDeleteDialog(customer),
          onDismissed: (_) => _removeCustomer(customer),
          child: AppCard(
            onTap: () => _openDetail(customer),
            onLongPress: () => _deleteWithConfirmation(customer),
            child: Row(
              children: <Widget>[
                if (showOrderIcon)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: colors.onPrimaryContainer,
                      size: 22,
                    ),
                  )
                else
                  CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: Text(_initial(customer.name)),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(customer.name, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 4),
                      Text(
                        (customer.phone == null || customer.phone!.isEmpty)
                            ? l10n.noPhone
                            : formatPhone(customer.phone!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Confirmation dialog that shows a spinner on the Delete button while the
/// row is being removed from the database.
class _DeleteCustomerDialog extends StatefulWidget {
  const _DeleteCustomerDialog({required this.onDelete});

  /// Performs the delete and returns true on success.
  final Future<bool> Function() onDelete;

  @override
  State<_DeleteCustomerDialog> createState() => _DeleteCustomerDialogState();
}

class _DeleteCustomerDialogState extends State<_DeleteCustomerDialog> {
  bool _isDeleting = false;

  Future<void> _delete() async {
    Haptics.error();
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
    AppSnackbar.error(context, l10n.deleteFailed);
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
