import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../db/database_helper.dart';
import '../features/customers/customers_logic.dart';
import '../features/orders/order_totals.dart';
import '../features/orders/orders_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/measurement_catalog.dart';
import '../models/measurement_set.dart';
import '../models/order.dart';
import '../services/shop_profile.dart';
import '../ui/design/app_icons.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import '../utils/whatsapp.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/measurement_input.dart';
import '../widgets/order_card.dart';
import '../widgets/order_status_sheet.dart';
import '../widgets/measurement_slip.dart';
import 'add_customer_screen.dart';
import 'add_order_screen.dart';
import 'order_detail_screen.dart';

/// Read-only profile of one customer with Measurement and Orders tabs.
class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customer});

  final Customer customer;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final OrdersRepository _ordersRepository = OrdersRepository();

  late Customer _customer;
  late TabController _tabController;
  List<Order> _orders = <Order>[];
  List<MeasurementSet> _sets = <MeasurementSet>[];
  double _balance = 0;
  bool _unpaidOnly = false;
  bool _isLoading = true;
  bool _isSharing = false;
  final GlobalKey _slipFullKey = GlobalKey();
  final GlobalKey _slipFirstKey = GlobalKey();
  final GlobalKey _slipSecondKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _customer = widget.customer;
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final int? id = _customer.id;
    if (id == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final List<Future<dynamic>> futures = <Future<dynamic>>[
        _database.getCustomer(id),
        _database.getOrdersByCustomer(id),
        _database.getCustomerBalance(id),
        _database.getMeasurementSets(id),
      ];
      final List<dynamic> values = await Future.wait<dynamic>(futures);

      if (!mounted) return;
      setState(() {
        _customer = values[0] as Customer? ?? _customer;
        _orders = values[1] as List<Order>;
        _balance = values[2] as double;
        _sets = values[3] as List<MeasurementSet>;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load customer: $error');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reloadOrders() async {
    final int? id = _customer.id;
    if (id == null) return;
    try {
      final List<Order> orders = await _database.getOrdersByCustomer(id);
      final double balance = await _database.getCustomerBalance(id);
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _balance = balance;
      });
    } catch (error) {
      debugPrint('Failed to reload orders: $error');
    }
  }

  Future<void> _edit() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddCustomerScreen(customer: _customer, initialStep: 1),
      ),
    );
    if (saved == true) await _loadData();
  }

  Future<void> _newOrder() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddOrderScreen(customer: _customer),
      ),
    );
    if (saved == true) await _reloadOrders();
  }

  Future<void> _openOrder(Order order) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order)),
    );
    await _reloadOrders();
  }

  Future<void> _changeOrderStatus(Order order) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? selected = await showOrderStatusSheet(
      context,
      current: order.status,
    );
    if (selected == null || selected == order.status || !mounted) return;
    try {
      await _ordersRepository.setStatus(order, selected);
      if (!mounted) return;
      AppSnackbar.success(context, l10n.statusUpdated);
      await _reloadOrders();
    } catch (error) {
      debugPrint('Failed to update order status: $error');
      if (mounted) AppSnackbar.error(context, l10n.saveFailed);
    }
  }

  Future<void> _launch(Uri uri) async {
    try {
      final bool opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('No app found for $uri');
    } catch (error) {
      debugPrint('Failed to launch $uri: $error');
      if (mounted) {
        AppSnackbar.error(context, AppLocalizations.of(context).launchFailed);
      }
    }
  }

  void _call() {
    final String? phone = _customer.phone;
    if (phone == null || phone.isEmpty) return;
    _launch(Uri.parse('tel:${normalizeCallNumber(phone)}'));
  }

  void _message() {
    final String? phone = _customer.phone;
    if (phone == null || phone.isEmpty) return;
    openWhatsApp(context, phone, '');
  }

  Future<void> _share() async {
    if (_sets.isEmpty || _isSharing) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _isSharing = true);

    final DateTime date = DateTime.now();
    final ShopProfile shop = ShopProfileStore.notifier.value;
    final OverlayState overlay = Overlay.of(context);
    final OverlayEntry entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000,
        top: -10000,
        child: MeasurementSlipPack(
          customer: _customer,
          sets: _sets,
          shopName: shop.shopName,
          shopMobile: shop.mobile,
          shopAddress: shop.address,
          date: date,
          fullKey: _slipFullKey,
          firstKey: _slipFirstKey,
          secondKey: _slipSecondKey,
        ),
      ),
    );

    overlay.insert(entry);
    try {
      // The slip is laid out at a fixed width in the overlay (never Offstage
      // and never inside Skeletonizer). Two frame endings guarantee layout,
      // paint and font fallback are complete before toImage is called.
      await waitForSlipPaint();
      await shareMeasurementSlip(
        fullKey: _slipFullKey,
        firstKey: _slipFirstKey,
        secondKey: _slipSecondKey,
        l10n: l10n,
        customerName: _customer.name,
        customerNumber: _customer.customerNo,
      );
    } catch (error) {
      debugPrint('Failed to share: $error');
      if (mounted) AppSnackbar.error(context, l10n.shareFailed);
    } finally {
      entry.remove();
      if (mounted) setState(() => _isSharing = false);
    }
  }

  String _sectionTitle(String section, AppLocalizations l10n) {
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    switch (section) {
      case MeasurementGarment.qameez:
        return isUrdu
            ? MeasurementCatalog.garmentLabelUr(section)
            : MeasurementCatalog.garmentLabelEn(section);
      case MeasurementGarment.shalwar:
        return isUrdu
            ? MeasurementCatalog.garmentLabelUr(section)
            : MeasurementCatalog.garmentLabelEn(section);
      default:
        return l10n.featuresSection;
    }
  }

  String _fieldLabel(MeasurementFieldDef def) {
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu ? def.labelUr : def.labelEn;
  }

  String _choiceLabel(MeasurementChoice choice) {
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu ? choice.labelUr : choice.labelEn;
  }

  List<MapEntry<String, String>> _rowsForSet(
    MeasurementSet set,
    AppLocalizations l10n,
  ) {
    final List<MapEntry<String, String>> rows = <MapEntry<String, String>>[];

    for (final MeasurementFieldDef field in MeasurementCatalog.forGarment(
      set.garmentType,
    )) {
      if (field.key == 'notes') {
        final String? notes = set.notes;
        if (notes != null && notes.isNotEmpty) {
          rows.add(MapEntry<String, String>(notes, _fieldLabel(field)));
        }
        continue;
      }

      switch (field.type) {
        case MeasurementFieldType.inches:
        case MeasurementFieldType.count:
          final double? value = set.values[field.key];
          if (value != null) {
            rows.add(
              MapEntry<String, String>(
                formatMeasurementText(value, step: field.fractionStep),
                _fieldLabel(field),
              ),
            );
          }
        case MeasurementFieldType.choice:
          final Object? value = set.styles[field.key];
          if (value is String && value.isNotEmpty) {
            final MeasurementChoice? matched = field.choices
                .cast<MeasurementChoice?>()
                .firstWhere(
                  (MeasurementChoice? choice) => choice?.code == value,
                  orElse: () => null,
                );
            final String label = matched == null
                ? value
                : _choiceLabel(matched);
            rows.add(MapEntry<String, String>(label, _fieldLabel(field)));
          }
        case MeasurementFieldType.flag:
          // Unticked checkboxes and dropdowns without a choice are hidden.
          if (set.styles[field.key] == true) {
            rows.add(MapEntry<String, String>('✓', _fieldLabel(field)));
          }
        case MeasurementFieldType.text:
          final Object? value = set.styles[field.key];
          if (value is String && value.isNotEmpty) {
            rows.add(MapEntry<String, String>(value, _fieldLabel(field)));
          }
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_customer.name)),
      floatingActionButton: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 8),
        child: SizedBox(
          height: 44,
          child: ElevatedButton.icon(
            onPressed: _newOrder,
            icon: Icon(AppIcons.plus, size: 18),
            label: Text(l10n.newOrderButton),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
              ),
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Skeletonizer(
        enabled: _isLoading,
        effect: ShimmerEffect(
          baseColor: colors.surfaceContainerHighest,
          highlightColor: colors.surfaceContainerLow,
        ),
        child: ListWidth(
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildInfoCard(l10n),
                const SizedBox(height: 8),
                _buildKhataRow(l10n),
                const SizedBox(height: 8),
                TabBar(
                  controller: _tabController,
                  labelColor: colors.primary,
                  unselectedLabelColor: colors.onSurfaceVariant,
                  indicatorColor: colors.primary,
                  dividerColor: colors.outlineVariant,
                  labelStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(fontSize: 15),
                  tabs: <Widget>[
                    Tab(
                      icon: const Icon(Icons.straighten_outlined, size: 20),
                      text: l10n.measurementTab,
                    ),
                    Tab(
                      icon: Icon(AppIcons.order, size: 20),
                      text: '${l10n.ordersTab} (${_orders.length})',
                    ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: <Widget>[
                      _buildMeasurementsTab(l10n),
                      _buildOrdersTab(l10n),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKhataRow(AppLocalizations l10n) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double due = customerDue(_orders);
    final Color dueColor = due > 0 ? colors.error : colors.tertiary;
    return AppCard(
      verticalMargin: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        onTap: () {
          setState(() => _unpaidOnly = due > 0);
          _tabController.animateTo(1);
        },
        child: Row(
          children: <Widget>[
            Icon(AppIcons.cash, size: 18, color: colors.primary),
            const SizedBox(width: AppSpacing.rowGap),
            Expanded(
              child: Text(
                l10n.khata,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              due > 0
                  ? '${l10n.dueShortLabel} Rs ${formatWesternNumber(due)}'
                  : l10n.noDues,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: dueColor, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            Icon(
              AppIcons.chevron(context),
              size: 16,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final DateTime changed = _customer.updatedAt ?? _customer.createdAt;
    final bool hasPhone =
        _customer.phone != null && _customer.phone!.isNotEmpty;

    return AppCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initialsOf(_customer.name),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _customer.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                if (_customer.customerNo > 0)
                  Text(
                    l10n.customerNoPrefix('${_customer.customerNo}'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  hasPhone ? formatPhone(_customer.phone!) : l10n.noPhoneNumber,
                  style: theme.textTheme.bodyLarge,
                ),
                if (_customer.address != null && _customer.address!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _customer.address!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_customer.notes != null && _customer.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _customer.notes!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (_customer.updatedAt != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.lastChangedLabel}: ${formatMediumDate(context, changed)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasPhone) ...<Widget>[
            IconButton(
              tooltip: l10n.callButton,
              onPressed: _call,
              icon: const Icon(Icons.phone_outlined),
              color: colors.primary,
            ),
            if (canUseWhatsApp(_customer.phone!))
              IconButton(
                tooltip: l10n.messageButton,
                onPressed: _message,
                icon: const Icon(Icons.chat_outlined),
                color: colors.primary,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMeasurementsTab(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 96),
      children: <Widget>[
        Padding(
          // Line up with the content inside the cards below (16 + 8).
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.listHorizontalPadding + 8,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.measurementTab,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.shareButton,
                onPressed: _sets.isEmpty || _isSharing ? null : _share,
                icon: _isSharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
              ),
              IconButton(
                tooltip: l10n.editButton,
                onPressed: _edit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_sets.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.noMeasurements,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          for (final String section in <String>[
            MeasurementGarment.qameez,
            MeasurementGarment.shalwar,
            MeasurementGarment.suit,
          ]) ...<Widget>[..._buildSection(section, l10n)],
      ],
    );
  }

  List<Widget> _buildSection(String section, AppLocalizations l10n) {
    final MeasurementSet? set = _sets.cast<MeasurementSet?>().firstWhere(
      (MeasurementSet? item) => item?.garmentType == section,
      orElse: () => null,
    );
    if (set == null) return const <Widget>[];
    final List<MapEntry<String, String>> rows = _rowsForSet(set, l10n);
    if (rows.isEmpty) return const <Widget>[];

    final ThemeData theme = Theme.of(context);
    return <Widget>[
      AppCard(
        verticalMargin: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _sectionTitle(section, l10n),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.rowGap),
            ...rows.map(
              (MapEntry<String, String> row) =>
                  _measurementRow(row.key, row.value),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.rowGap),
    ];
  }

  bool _isNumericValue(String value) =>
      value.contains(RegExp(r'\d')) &&
      (value.contains('/') || double.tryParse(value) != null);

  Widget _measurementRow(String value, String label) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextStyle nameStyle = theme.textTheme.bodyMedium!.copyWith(
      color: colors.onSurfaceVariant,
      fontSize: 15,
      fontWeight: FontWeight.w400,
    );
    final TextStyle valueStyle = theme.textTheme.bodyLarge!.copyWith(
      color: colors.onSurface,
      fontSize: 17,
      fontWeight: FontWeight.w700,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: nameStyle)),
          const SizedBox(width: 12),
          Flexible(
            child: value == '✓'
                ? Icon(Icons.check_box, color: colors.primary, size: 18)
                : _isNumericValue(value)
                ? MeasurementValueText(
                    value: parseMeasurement(value),
                    style: valueStyle,
                  )
                : Text(value, textAlign: TextAlign.end, style: valueStyle),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTab(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final List<Order> orders = _unpaidOnly
        ? _orders.where((Order order) => order.balance > 0).toList()
        : _orders;

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 96),
      children: <Widget>[
        AppCard(
          child: Row(
            children: <Widget>[
              Expanded(child: Text(l10n.totalBalanceLabel)),
              Text(
                formatNumber(context, _balance),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (orders.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.noOrdersForCustomer,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          ...orders.map(
            (Order order) => OrderCard(
              order: order,
              showCustomer: false,
              onTap: () => _openOrder(order),
              onStatusTap: () => _changeOrderStatus(order),
            ),
          ),
      ],
    );
  }
}
