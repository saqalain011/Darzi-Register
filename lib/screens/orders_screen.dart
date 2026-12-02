import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../features/orders/orders_logic.dart';
import '../features/orders/orders_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/order_status_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/loading_button.dart';
import '../widgets/order_card.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/order_status_sheet.dart';
import 'add_order_screen.dart';
import 'order_detail_screen.dart';

/// Premium Orders tab: one joined query, pure filtering/grouping and quick
/// status changes from the shared [OrderCard].
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.repository});

  final OrdersRepository? repository;

  @override
  State<OrdersScreen> createState() => OrdersScreenState();
}

/// Public so the shell can refresh the list when its tab is opened.
class OrdersScreenState extends State<OrdersScreen> {
  late final OrdersRepository _repository;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<Order> _allOrders = <Order>[];
  String _query = '';
  String? _statusFilter;
  bool _isLoading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? OrdersRepository();
    _loadOrders();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Refreshes the list from the database.
  Future<void> reload() => _loadOrders();

  /// Applies a status filter requested by the dashboard's "See all" actions.
  void applyStatusFilter(String? status) {
    if (status == null || !mounted) return;
    setState(() => _statusFilter = status);
  }

  Future<void> _loadOrders() async {
    final int requestId = ++_requestId;
    final DateTime started = DateTime.now();
    if (mounted) setState(() => _isLoading = true);
    try {
      final List<Order> orders = await _repository.fetchAll();
      final Duration elapsed = DateTime.now().difference(started);
      if (elapsed < const Duration(milliseconds: 400)) {
        await Future<void>.delayed(const Duration(milliseconds: 400) - elapsed);
      }
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _allOrders = orders;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load orders: $error');
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _allOrders = <Order>[];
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

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _statusFilter = null;
    });
  }

  void _setStatusFilter(String? status) {
    if (_statusFilter == status) return;
    setState(() => _statusFilter = status);
  }

  Future<void> _openNewOrder() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddOrderScreen()),
    );
    if (saved == true) await reload();
  }

  Future<void> _openDetail(Order order) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order)),
    );
    await reload();
  }

  Future<bool> _writeStatus(
    Order order,
    String status,
    AppLocalizations l10n,
  ) async {
    try {
      await _repository.setStatus(order, status);
      return true;
    } catch (error) {
      debugPrint('Failed to update order status: $error');
      if (mounted) AppSnackbar.error(context, l10n.saveFailed);
      return false;
    }
  }

  Future<void> _changeStatus(Order order) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? selected = await showOrderStatusSheet(
      context,
      current: order.status,
    );
    if (selected == null || selected == order.status || !mounted) return;

    if (selected == OrderStatus.delivered && order.balance > 0) {
      final DeliveryAction? action = await showDeliverySheet(
        context: context,
        order: order,
        onConfirm: (DeliveryAction action) async {
          try {
            if (action == DeliveryAction.receiveAndDeliver) {
              await _repository.receivePaymentAndDeliver(
                order,
                order.balance,
                DateTime.now(),
                l10n.paidAtDelivery,
              );
            } else {
              await _repository.setStatus(order, OrderStatus.delivered);
            }
            return true;
          } catch (error) {
            debugPrint('Failed to deliver order: $error');
            if (mounted) AppSnackbar.error(context, l10n.saveFailed);
            return false;
          }
        },
      );
      if (action == null || !mounted) return;
      AppSnackbar.success(
        context,
        action == DeliveryAction.receiveAndDeliver
            ? l10n.paymentAndDeliverySuccess
            : l10n.deliveryOnlySuccess,
      );
      await reload();
      return;
    }

    if (selected == OrderStatus.delivered && order.balance <= 0) {
      final bool confirmed =
          await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(l10n.deliveryTitle),
              content: Text(l10n.deliveryConfirm),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.cancelButton),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          ) ??
          false;
      if (!confirmed || !mounted) return;
      if (!await _writeStatus(order, selected, l10n) || !mounted) return;
      AppSnackbar.success(context, l10n.deliveryOnlySuccess);
      await reload();
      return;
    }

    if (!await _writeStatus(order, selected, l10n) || !mounted) return;
    AppSnackbar.success(context, l10n.statusUpdated);
    await reload();
  }

  String _groupLabel(AppLocalizations l10n, OrderGroupKey key) => switch (key) {
    OrderGroupKey.overdue => l10n.groupOverdue,
    OrderGroupKey.today => l10n.groupToday,
    OrderGroupKey.tomorrow => l10n.groupTomorrow,
    OrderGroupKey.thisWeek => l10n.groupThisWeek,
    OrderGroupKey.later => l10n.groupLater,
    OrderGroupKey.delivered => l10n.groupDelivered,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<Order> visible = filterOrders(_allOrders, _statusFilter, _query);
    final List<OrderGroup> groups = groupOrders(visible, DateTime.now());
    final Map<String, int> counts = statusCounts(_allOrders);
    final int active = activeOrderCount(_allOrders);
    final double due = totalRemaining(_allOrders);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewOrder,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
        shape: StadiumBorder(
          side: BorderSide(color: colors.onPrimary, width: 2),
        ),
        icon: Icon(AppIcons.plus, size: 18),
        label: Text(l10n.newOrderButton),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: reload,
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
                      Text(
                        l10n.ordersTitle,
                        style: DesignTokens.screenTitle(colors.onSurface),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.ordersSummary(active, formatWesternNumber(due)),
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
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchOrdersNewHint,
                        prefixIcon: Icon(
                          AppIcons.search,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                tooltip: l10n.clearFilters,
                                icon: Icon(AppIcons.close),
                                onPressed: _clearFilters,
                              )
                            : null,
                        isDense: true,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12, bottom: 4),
                  child: SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.listHorizontalPadding,
                        end: AppSpacing.listHorizontalPadding,
                      ),
                      itemCount: 5,
                      itemBuilder: (BuildContext context, int index) {
                        final String? status = index == 0
                            ? null
                            : OrderStatus.values[index - 1];
                        final String label = index == 0
                            ? l10n.filterAll
                            : orderStatusLabel(l10n, status!);
                        final int? count = index == 4
                            ? null
                            : (index == 0 ? _allOrders.length : counts[status]);
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Center(
                            child: _FilterChip(
                              label: count == null ? label : '$label ($count)',
                              selected: _statusFilter == status,
                              onTap: () => _setStatusFilter(status),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (_isLoading) ...<Widget>[
                for (int index = 0; index < 5; index++)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.listHorizontalPadding,
                        end: AppSpacing.listHorizontalPadding,
                        bottom: 10,
                      ),
                      child: Skeletonizer(
                        enabled: true,
                        child: const _OrderSkeletonCard(),
                      ),
                    ),
                  ),
              ] else if (_allOrders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: AppIcons.order,
                    title: l10n.noOrders,
                    message: l10n.noOrdersLine,
                    action: LoadingButton(
                      label: l10n.newOrderButton,
                      icon: AppIcons.plus,
                      onPressed: _openNewOrder,
                    ),
                  ),
                )
              else if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: AppIcons.search,
                    title: l10n.noMatchingOrders,
                    message: l10n.searchOrdersNewHint,
                    action: TextButton(
                      onPressed: _clearFilters,
                      child: Text(l10n.clearFilters),
                    ),
                  ),
                )
              else
                ...groups.expand<Widget>(
                  (OrderGroup group) => <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.listHorizontalPadding,
                          end: AppSpacing.listHorizontalPadding,
                          top: 16,
                          bottom: 8,
                        ),
                        child: Text(
                          '${_groupLabel(l10n, group.key)} · ${group.orders.length}',
                          style: DesignTokens.sectionLabel(
                            colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    SliverList.builder(
                      itemCount: group.orders.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Order order = group.orders[index];
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.listHorizontalPadding,
                            end: AppSpacing.listHorizontalPadding,
                            bottom: 10,
                          ),
                          child: OrderCard(
                            order: order,
                            onTap: () => _openDetail(order),
                            onStatusTap: () => _changeStatus(order),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 128)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrderStatusColors statusColors = OrderStatusColors.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? statusColors.selectedChipBg : colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
            border: Border.all(
              color: selected
                  ? statusColors.selectedChipBg
                  : colors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style:
                DesignTokens.rowSubtitle(
                  selected
                      ? statusColors.selectedChipText
                      : colors.onSurfaceVariant,
                ).copyWith(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                ),
          ),
        ),
      ),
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
            Text(
              title,
              style: DesignTokens.rowTitle(colors.onSurface),
              textAlign: TextAlign.center,
            ),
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

class _OrderSkeletonCard extends StatelessWidget {
  const _OrderSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AppCard(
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
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 12,
                      width: 120,
                      color: colors.surfaceContainerHighest,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      width: 180,
                      color: colors.surfaceContainerHighest,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 10,
            width: double.infinity,
            color: colors.surfaceContainerHighest,
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            width: double.infinity,
            color: colors.surfaceContainerHighest,
          ),
        ],
      ),
    );
  }
}
