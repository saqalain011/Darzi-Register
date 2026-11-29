import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../db/database_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';
import '../utils/formatters.dart';
import '../utils/haptics.dart';
import '../widgets/app_card.dart';
import '../widgets/app_spacing.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/skeleton_list.dart';
import 'add_order_screen.dart';
import 'order_detail_screen.dart';

/// Lists every order with status filters, a customer search and a skeleton
/// while the first database read is running.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => OrdersScreenState();
}

/// Public so the shell can refresh the list when its tab is opened.
class OrdersScreenState extends State<OrdersScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final TextEditingController _searchController = TextEditingController();

  List<Order> _orders = <Order>[];
  String _query = '';

  /// Null means "All"; otherwise one of [OrderStatus.values].
  String? _statusFilter;
  bool _isLoading = true;

  /// Used to ignore results of an older search that finishes late.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Refreshes the list from the database, e.g. when the tab is opened.
  Future<void> reload() => _loadOrders();

  /// Loads orders using the current filter and search text.
  Future<void> _loadOrders() async {
    final int requestId = ++_requestId;
    try {
      final List<Order> orders = await _database.getOrders(
        status: _statusFilter,
        query: _query,
      );

      // A newer search may have started while this one was running.
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (error) {
      // Keep the screen usable if the database cannot be opened.
      debugPrint('Failed to load orders: $error');
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _orders = <Order>[];
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _query = value.trim();
    _loadOrders();
  }

  void _setStatusFilter(String? status) {
    if (_statusFilter == status) return;
    setState(() => _statusFilter = status);
    _loadOrders();
  }

  /// Opens the form, then refreshes the list if an order was saved.
  Future<void> _openNewOrder() async {
    Haptics.light();
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddOrderScreen()),
    );
    if (saved == true) await _loadOrders();
  }

  /// Opens an order, then refreshes because its status or payments may change.
  Future<void> _openDetail(Order order) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order)),
    );
    await _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ordersTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewOrder,
        // Not Icons.add: the bottom bar already uses that icon, and widget
        // tests (and users) should be able to tell the two actions apart.
        icon: const Icon(Icons.post_add),
        label: Text(l10n.newOrderButton),
      ),
      body: ListWidth(
        child: Column(
          children: <Widget>[
            // Search by customer name.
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
                  hintText: l10n.searchOrdersHint,
                  prefixIcon: const Icon(Icons.search),

                  isDense: true,
                ),
              ),
            ),

            // Status filters: All, Pending, Ready, Delivered.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.listHorizontalPadding,
                vertical: 4,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.filterAll),
                      selected: _statusFilter == null,
                      onSelected: (_) => _setStatusFilter(null),
                    ),
                    ...OrderStatus.values.map(
                      (String status) => ChoiceChip(
                        label: Text(orderStatusLabel(l10n, status)),
                        selected: _statusFilter == status,
                        onSelected: (bool selected) {
                          if (selected) _setStatusFilter(status);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),

            Expanded(child: _buildList(l10n)),
          ],
        ),
      ),
    );
  }

  /// Skeleton while loading, then the real list.
  Widget _buildList(AppLocalizations l10n) {
    return SkeletonList(
      isLoading: _isLoading,
      itemCount: 5,
      itemBuilder: (BuildContext context, int index) =>
          const _OrderSkeletonCard(),
      child: _buildContent(l10n),
    );
  }

  /// The real list, or the empty state.
  Widget _buildContent(AppLocalizations l10n) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (_orders.isEmpty) {
      final bool isFiltered = _query.isNotEmpty || _statusFilter != null;

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                isFiltered ? l10n.noOrderSearchResults : l10n.noOrders,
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
      // Leave room for the floating "New Order" button.
      padding: const EdgeInsets.only(top: 4, bottom: 96),
      itemCount: _orders.length,
      itemBuilder: (BuildContext context, int index) {
        final Order order = _orders[index];
        return _OrderCard(order: order, onTap: () => _openDetail(order));
      },
    );
  }
}

/// One order card in the list.
class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // Highlight the delivery date when it is overdue or due very soon.
    final DateTime today = dateOnly(DateTime.now());
    final int daysLeft = dateOnly(order.deliveryDate).difference(today).inDays;
    final bool isOverdue =
        order.status != OrderStatus.delivered && daysLeft < 0;
    final bool isDueSoon =
        order.status != OrderStatus.delivered && daysLeft >= 0 && daysLeft <= 2;

    final Color deliveryColor = isOverdue
        ? colors.error
        : isDueSoon
        ? colors.tertiary
        : colors.onSurfaceVariant;
    final String? warning = isOverdue
        ? l10n.overdueTooltip
        : isDueSoon
        ? l10n.dueSoonTooltip
        : null;

    final Widget deliveryIcon = Icon(
      isOverdue ? Icons.warning_amber_rounded : Icons.event_outlined,
      size: 16,
      color: deliveryColor,
    );

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: colors.onPrimaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  order.customerName ?? '',
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.garmentQuantity(
              garmentTypeLabel(l10n, order.garmentType),
              formatNumber(context, order.quantity),
            ),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              if (warning != null)
                Tooltip(message: warning, child: deliveryIcon)
              else
                deliveryIcon,
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${l10n.deliveryLabel}: '
                  '${formatShortDate(context, order.deliveryDate)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: deliveryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${l10n.balanceLabel}: '
                  '${formatNumber(context, order.balance)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dummy card used to shape the skeleton list.
class _OrderSkeletonCard extends StatelessWidget {
  const _OrderSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  BoneMock.fullName,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(BoneMock.chars(6), style: theme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(BoneMock.words(2), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  BoneMock.chars(12),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Text(BoneMock.chars(8), style: theme.textTheme.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }
}
