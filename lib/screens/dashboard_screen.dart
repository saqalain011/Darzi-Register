import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../features/customers/customers_logic.dart';
import '../features/customers/customers_refresh.dart';
import '../features/dashboard/dashboard_logic.dart';
import '../features/dashboard/dashboard_repository.dart';
import '../features/dashboard/dashboard_snapshot.dart';
import '../features/dashboard/dashboard_widgets.dart';
import '../features/navigation/main_tab_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../services/shop_profile.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/order_status_colors.dart';
import '../utils/formatters.dart';
import '../utils/whatsapp.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/order_card.dart';
import '../widgets/order_status_chip.dart';
import 'add_order_screen.dart';
import 'customer_detail_screen.dart';
import 'dues_screen.dart';
import 'order_detail_screen.dart';
import 'receive_payment_sheet.dart';

/// Premium home dashboard: raw data loaded here, all maths in pure helpers.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.repository, this.now});

  final DashboardRepository? repository;
  final DateTime? now;

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  late final DashboardRepository _repository;
  final MainTabController _tabs = MainTabController.instance;

  DashboardSnapshot? _snapshot;
  bool _isLoading = true;
  int _requestId = 0;

  DateTime get _now => widget.now ?? DateTime.now();
  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? DashboardRepository();
    CustomersRefreshNotifier.notifier.addListener(_onDataChanged);
    _load();
  }

  @override
  void dispose() {
    CustomersRefreshNotifier.notifier.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) _load();
  }

  /// Reloads raw rows and recomputes every derived value.
  Future<void> reload() async {
    final int requestId = ++_requestId;
    final DateTime started = DateTime.now();
    if (mounted) setState(() => _isLoading = true);
    try {
      final DashboardRows rows = await _repository.fetch();
      final Duration elapsed = DateTime.now().difference(started);
      if (elapsed < const Duration(milliseconds: 400)) {
        await Future<void>.delayed(const Duration(milliseconds: 400) - elapsed);
      }
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _snapshot = buildDashboardSnapshot(rows, _now);
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load dashboard: $error');
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _snapshot = buildDashboardSnapshot(
          const DashboardRows(
            orders: <Order>[],
            payments: <Payment>[],
            customers: <Customer>[],
          ),
          _now,
        );
        _isLoading = false;
      });
    }
  }

  Future<void> _load() => reload();

  Future<void> _openNewOrder() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddOrderScreen()),
    );
    if (saved == true) await _load();
  }

  Future<void> _openOrderDetail(Order order) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order)),
    );
    await _load();
  }

  Future<void> _openCustomerDetail(Customer customer) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customer: customer),
      ),
    );
    await _load();
  }

  Future<void> _openDaySheet(int index) async {
    final DashboardSnapshot snapshot = _snapshot!;
    final AppLocalizations l10n = _l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final DateTime day = snapshot.week.days[index].date;
    final String title = index == 0
        ? l10n.dateToday
        : DateFormat.EEEE(locale).format(day);
    final List<Order> orders = ordersForWeekDay(
      snapshot.rows.orders,
      snapshot.now,
      index,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (BuildContext context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        minChildSize: 0.3,
        builder: (BuildContext context, ScrollController controller) {
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(
                  l10n.dayOrdersTitle(title),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: orders.isEmpty
                    ? Center(child: Text(l10n.noOrdersThisDay))
                    : ListView.builder(
                        controller: controller,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.listHorizontalPadding,
                          vertical: 4,
                        ),
                        itemCount: orders.length,
                        itemBuilder: (BuildContext context, int itemIndex) {
                          final Order order = orders[itemIndex];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: OrderCard(
                              order: order,
                              now: snapshot.now,
                              onTap: () => _openOrderDetail(order),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openReceivePayment() async {
    final DashboardSnapshot? snapshot = _snapshot;
    if (snapshot == null) return;
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ReceivePaymentSheet(
        orders: snapshot.rows.orders,
        customers: snapshot.rows.customers,
      ),
    );
    if (saved == true) {
      await _load();
      if (mounted) {
        AppSnackbar.success(context, _l10n.paymentSaved);
      }
    }
  }

  String _shopSuffix() {
    final String name = ShopProfileStore.notifier.value.shopName.trim();
    return name.isEmpty ? '' : '— $name';
  }

  void _notify(Order order) {
    final AppLocalizations l10n = _l10n;
    final String phone = order.customerPhone ?? '';
    if (phone.trim().isEmpty) return;
    final String name = order.customerName ?? '';
    final String garment = garmentTypeLabel(l10n, order.garmentType);
    final String number = order.id == null ? '' : '#${order.id}';
    final String balance = order.balance > 0
        ? ' ${l10n.rsDue(formatWesternNumber(order.balance))}'
        : '';
    openWhatsApp(
      context,
      phone,
      l10n.readyMessage(name, number, garment, _shopSuffix(), balance),
    );
  }

  void _remind(String name, String phone, double amount) {
    if (phone.trim().isEmpty) return;
    openWhatsApp(
      context,
      phone,
      _l10n.remindMessage(
        name,
        'Rs ${formatWesternNumber(amount)}',
        _shopSuffix(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = _l10n;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final OrderStatusColors ui = OrderStatusColors.of(context);
    final String locale = Localizations.localeOf(context).languageCode;
    final String dateText = DateFormat('EEEE, d MMMM', locale).format(_now);
    final List<String> weekdayLabels = <String>[
      for (int index = 0; index < 7; index++)
        DateFormat.E(locale)
            .format(DateTime(_now.year, _now.month, _now.day + index)),
    ];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: reload,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: _Header(
                dateText: dateText,
                onAvatarTap: () => _tabs.selectTab(4),
              ),
            ),
            if (_isLoading || _snapshot == null)
              const SliverToBoxAdapter(
                child: SizedBox(height: 720, child: DashboardSkeleton()),
              )
            else
              ..._content(l10n, colors, ui, weekdayLabels),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    AppLocalizations l10n,
    ColorScheme colors,
    OrderStatusColors ui,
    List<String> weekdayLabels,
  ) {
    final DashboardSnapshot snapshot = _snapshot!;
    final TodayStats stats = snapshot.stats;
    final bool hasOrders = snapshot.rows.orders.isNotEmpty;

    return <Widget>[
      SliverToBoxAdapter(
        child: _HeroCard(
          stats: stats,
          hasOrders: hasOrders,
          onNewOrder: _openNewOrder,
        ),
      ),
      SliverToBoxAdapter(
        child: _WeekCard(
          snapshot: snapshot,
          weekdayLabels: weekdayLabels,
          onDayTap: _openDaySheet,
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.listHorizontalPadding,
            vertical: 8,
          ),
          child: Row(
            children: <Widget>[
              QuickActionTile(
                icon: AppIcons.newOrder,
                label: l10n.newOrderAction,
                onTap: _openNewOrder,
              ),
              const SizedBox(width: 8),
              QuickActionTile(
                icon: AppIcons.cash,
                label: l10n.receivePaymentAction,
                onTap: _openReceivePayment,
              ),
              const SizedBox(width: 8),
              QuickActionTile(
                icon: AppIcons.search,
                label: l10n.findCustomerAction,
                onTap: _tabs.goToCustomersAndFocusSearch,
              ),
            ],
          ),
        ),
      ),
      if (snapshot.ready.isNotEmpty) ...<Widget>[
        DashboardSectionHeader(
          title: l10n.readyForPickup,
          onSeeAll: () => _tabs.goToOrders(OrderStatus.ready),
        ),
        SliverList.builder(
          itemCount: snapshot.ready.length,
          itemBuilder: (BuildContext context, int index) {
            final ReadyRow row = snapshot.ready[index];
            final Order order = row.order;
            final String when = row.daysSince <= 0
                ? l10n.sinceToday
                : row.daysSince == 1
                ? l10n.sinceYesterday
                : l10n.sinceDays(row.daysSince);
            final String subtitle = l10n.readySince(
              order.quantity,
              garmentTypeLabel(l10n, order.garmentType),
              when,
            );
            return DashboardTile(
              leading: DashboardIconSquare(icon: AppIcons.order),
              title: order.customerName ?? '',
              subtitle: subtitle,
              trailing: MessagePill(
                label: l10n.notifyButton,
                enabled: (order.customerPhone ?? '').trim().isNotEmpty,
                onTap: () => _notify(order),
              ),
              onTap: () => _openOrderDetail(order),
            );
          },
        ),
      ],
      if (snapshot.dueSoon.orders.isNotEmpty) ...<Widget>[
        DashboardSectionHeader(
          title: l10n.dueSoon,
          onSeeAll: () => _tabs.goToOrders(null),
        ),
        SliverList.builder(
          itemCount: snapshot.dueSoon.orders.length,
          itemBuilder: (BuildContext context, int index) {
            final Order order = snapshot.dueSoon.orders[index];
            final int? days = order.hasDeliveryDate
                ? daysUntil(order, snapshot.now)
                : null;
            return DashboardTile(
              leading: DashboardIconSquare(icon: AppIcons.order),
              title: order.customerName ?? '',
              subtitle:
                  '${order.quantity} × '
                  '${garmentTypeLabel(l10n, order.garmentType)}',
              trailing: _duePill(l10n, ui, days, order),
              onTap: () => _openOrderDetail(order),
            );
          },
        ),
      ],
      if (snapshot.dues.customers.isNotEmpty) ...<Widget>[
        DashboardSectionHeader(
          title: l10n.moneyToCollect,
          onSeeAll: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => DuesScreen(customers: snapshot.rows.customers),
            ),
          ),
        ),
        SliverList.builder(
          itemCount: snapshot.dues.customers.length,
          itemBuilder: (BuildContext context, int index) {
            final TopDue due = snapshot.dues.customers[index];
            final Customer? customer = _customerFor(due.customerId);
            final String phone = customer?.phone ?? '';
            return DashboardTile(
              leading: DashboardAvatar(initials: initialsOf(due.name)),
              title: due.name,
              subtitle: l10n.rsDue(formatWesternNumber(due.amount)),
              trailing: MessagePill(
                label: l10n.remindButton,
                enabled: phone.trim().isNotEmpty,
                onTap: () => _remind(due.name, phone, due.amount),
              ),
              onTap: () {
                if (customer != null) _openCustomerDetail(customer);
              },
            );
          },
        ),
      ],
      SliverToBoxAdapter(child: _MonthCard(month: snapshot.month)),
    ];
  }

  Customer? _customerFor(int id) {
    for (final Customer customer in _snapshot!.rows.customers) {
      if (customer.id == id) return customer;
    }
    return null;
  }

  Widget _duePill(
    AppLocalizations l10n,
    OrderStatusColors ui,
    int? days,
    Order order,
  ) {
    final (Color background, Color foreground, String text) = _duePillData(
      l10n,
      ui,
      days,
      order,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }

  (Color, Color, String) _duePillData(
    AppLocalizations l10n,
    OrderStatusColors ui,
    int? days,
    Order order,
  ) {
    if (days == null) {
      return (ui.pendingBg, ui.pendingText, l10n.noDate);
    }
    if (days < 0) {
      return (ui.lateBg, ui.lateText, l10n.dateDaysLate(-days));
    }
    if (days == 0) {
      return (ui.inProgressBg, ui.inProgressText, l10n.dateToday);
    }
    if (days == 1) {
      return (ui.pendingBg, ui.pendingText, l10n.dateTomorrow);
    }
    return (
      ui.pendingBg,
      ui.pendingText,
      formatShortDate(context, order.deliveryDate),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dateText, required this.onAvatarTap});

  final String dateText;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final OrderStatusColors ui = OrderStatusColors.of(context);

    return ValueListenableBuilder<ShopProfile>(
      valueListenable: ShopProfileStore.notifier,
      builder: (BuildContext context, ShopProfile profile, Widget? child) {
        final String name = profile.shopName.trim();
        final String display = name.isEmpty ? l10n.appTitle : name;
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            top: 18,
            start: 20,
            end: 20,
            bottom: 14,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      dateText,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      display,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ui.inProgressBg,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: profile.photoPath.isNotEmpty
                      ? Image.file(
                          File(profile.photoPath),
                          fit: BoxFit.cover,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) => _InitialsAvatar(
                                name: display,
                                color: colors.primary,
                              ),
                        )
                      : _InitialsAvatar(name: display, color: colors.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initialsOf(name),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.stats,
    required this.hasOrders,
    required this.onNewOrder,
  });

  final TodayStats stats;
  final bool hasOrders;
  final VoidCallback onNewOrder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrderStatusColors ui = OrderStatusColors.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.listHorizontalPadding,
        vertical: 4,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ui.heroBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.dashboardToday,
                      style: TextStyle(
                        fontSize: 13,
                        color: ui.heroText.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (!hasOrders)
                      Text(
                        l10n.addFirstOrderLine,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      )
                    else if (stats.dueToday == 0) ...<Widget>[
                      Text(
                        l10n.nothingDueToday,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.ordersInProgress(stats.ready + stats.overdue),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ] else ...<Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            formatWesternNumber(stats.dueToday),
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.deliveriesDue,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.deliveredToGo(stats.deliveredToday, stats.toGo),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasOrders && stats.dueToday > 0) ...<Widget>[
                const SizedBox(width: 12),
                ProgressRing(
                  progress: stats.dueToday == 0
                      ? 0
                      : stats.deliveredToday / stats.dueToday,
                  label: l10n.progressRingLabel(
                    stats.deliveredToday,
                    stats.dueToday,
                  ),
                  centerText: '${stats.deliveredToday}/${stats.dueToday}',
                ),
              ],
            ],
          ),
          if (!hasOrders) ...<Widget>[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ElevatedButton(
                onPressed: onNewOrder,
                style: ElevatedButton.styleFrom(
                  foregroundColor: ui.heroBlue,
                  backgroundColor: Colors.white,
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(l10n.newOrderAction),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatBlock(
                  label: l10n.readyShort,
                  value: formatWesternNumber(stats.ready),
                  fill: ui.heroText.withValues(alpha: 0.16),
                  foreground: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatBlock(
                  label: l10n.groupOverdue,
                  value: formatWesternNumber(stats.overdue),
                  fill: ui.lateBg,
                  foreground: ui.lateText,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: _StatBlock(
                  label: l10n.toCollectShort,
                  value: 'Rs ${formatWesternNumber(stats.toCollect)}',
                  fill: ui.heroText.withValues(alpha: 0.16),
                  foreground: Colors.white,
                  flex: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.fill,
    required this.foreground,
    this.flex = false,
  });

  final String label;
  final String value;
  final Color fill;
  final Color foreground;
  final bool flex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: foreground,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: foreground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.snapshot,
    required this.weekdayLabels,
    required this.onDayTap,
  });

  final DashboardSnapshot snapshot;
  final List<String> weekdayLabels;
  final ValueChanged<int> onDayTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WeekWorkload week = snapshot.week;
    final String locale = Localizations.localeOf(context).languageCode;
    final String busiest = DateFormat.EEEE(locale)
        .format(week.days[week.busiestIndex].date);

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.next7Days,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                l10n.piecesCount(week.totalPieces),
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 112,
            child: WeekBars(
              days: week.days,
              labels: weekdayLabels,
              todayLabel: l10n.dateToday,
              onDayTap: onDayTap,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            week.totalPieces == 0
                ? l10n.noPiecesDue
                : l10n.busiestDay(busiest, week.busiestPieces),
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.month});

  final MonthCollected month;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    // Number ranges are locale-neutral and never wrap, even at 320dp.
    const List<String> labels = <String>['1–7', '8–14', '15–21', '22+'];

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.thisMonth,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                l10n.todayCollected(formatWesternNumber(month.collectedToday)),
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Rs ${formatWesternNumber(month.monthTotal)}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Text(
                l10n.collectedLabel,
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 56,
            child: MonthBars(
              amounts: month.buckets,
              currentBucket: month.currentBucket,
              labels: labels,
            ),
          ),
        ],
      ),
    );
  }
}
