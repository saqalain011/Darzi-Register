import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../db/database_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/measurement_catalog.dart';
import '../models/measurement_set.dart';
import '../models/order.dart';
import '../services/shop_profile.dart';
import '../utils/formatters.dart';
import '../utils/haptics.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/measurement_input.dart';
import '../widgets/measurement_slip.dart';
import '../widgets/order_status_chip.dart';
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
  final ShopProfileStore _shopProfileStore = const ShopProfileStore();

  late Customer _customer;
  late TabController _tabController;
  List<Order> _orders = <Order>[];
  List<MeasurementSet> _sets = <MeasurementSet>[];
  double _balance = 0;
  bool _isLoading = true;
  bool _isSharing = false;
  final GlobalKey _slipFullKey = GlobalKey();
  final GlobalKey _slipFirstKey = GlobalKey();
  final GlobalKey _slipSecondKey = GlobalKey();
  ShopProfile _shopProfile = const ShopProfile();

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
      _loadShopProfile();
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final List<Future<dynamic>> futures = <Future<dynamic>>[
        _database.getCustomer(id),
        _database.getOrdersByCustomer(id),
        _database.getCustomerBalance(id),
        _database.getMeasurementSets(id),
        _shopProfileStore.load(),
      ];
      final List<dynamic> values = await Future.wait<dynamic>(futures);

      if (!mounted) return;
      setState(() {
        _customer = values[0] as Customer? ?? _customer;
        _orders = values[1] as List<Order>;
        _balance = values[2] as double;
        _sets = values[3] as List<MeasurementSet>;
        _shopProfile = values[4] as ShopProfile;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load customer: $error');
      _loadShopProfile();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadShopProfile() async {
    try {
      final ShopProfile profile = await _shopProfileStore.load();
      if (mounted) setState(() => _shopProfile = profile);
    } catch (error) {
      debugPrint('Failed to load shop profile: $error');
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
    Haptics.light();
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddCustomerScreen(customer: _customer, initialStep: 1),
      ),
    );
    if (saved == true) await _loadData();
  }

  Future<void> _newOrder() async {
    Haptics.light();
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddOrderScreen(customer: _customer),
      ),
    );
    if (saved == true) await _reloadOrders();
  }

  Future<void> _openOrder(Order order) async {
    Haptics.light();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order)),
    );
    await _reloadOrders();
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
    Haptics.light();
    final String? phone = _customer.phone;
    if (phone == null || phone.isEmpty) return;
    _launch(Uri.parse('tel:${phoneDigits(phone)}'));
  }

  void _message() {
    Haptics.light();
    final String? phone = _customer.phone;
    if (phone == null || phone.isEmpty) return;
    final String digits = phoneDigits(phone);
    final String normalized = digits.startsWith('03')
        ? '92${digits.substring(1)}'
        : digits;
    _launch(Uri.parse('https://wa.me/$normalized'));
  }

  Future<void> _share() async {
    if (_sets.isEmpty || _isSharing) return;
    Haptics.light();
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _isSharing = true);

    final DateTime date = DateTime.now();
    final OverlayState overlay = Overlay.of(context);
    final OverlayEntry entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000,
        top: -10000,
        child: MeasurementSlipPack(
          customer: _customer,
          sets: _sets,
          shopName: _shopProfile.shopName,
          shopMobile: _shopProfile.mobile,
          date: date,
          fullKey: _slipFullKey,
          firstKey: _slipFirstKey,
          secondKey: _slipSecondKey,
        ),
      ),
    );

    overlay.insert(entry);
    try {
      // Give the off-screen pages one frame to lay out before measuring.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await shareMeasurementSlip(
        fullKey: _slipFullKey,
        firstKey: _slipFirstKey,
        secondKey: _slipSecondKey,
        l10n: l10n,
        customerName: _customer.name,
      );
      Haptics.success();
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newOrder,
        icon: const Icon(Icons.post_add),
        label: Text(l10n.newOrderButton),
      ),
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
                const SizedBox(height: 12),
                TabBar(
                  controller: _tabController,
                  onTap: (_) => Haptics.selection(),
                  labelColor: colors.primary,
                  unselectedLabelColor: colors.onSurfaceVariant,
                  indicatorColor: colors.primary,
                  dividerColor: colors.outlineVariant,
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: const TextStyle(fontSize: 13),
                  tabs: <Widget>[
                    Tab(
                      icon: const Icon(Icons.straighten_outlined, size: 20),
                      text: l10n.measurementTab,
                    ),
                    Tab(
                      icon: const Icon(Icons.receipt_long_outlined, size: 20),
                      text: l10n.ordersTab,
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

  Widget _buildInfoCard(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final DateTime changed = _customer.updatedAt ?? _customer.createdAt;
    final bool hasPhone =
        _customer.phone != null && _customer.phone!.isNotEmpty;

    return AppCard(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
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
                const SizedBox(height: 4),
                Text(
                  '${l10n.lastChangedLabel}: ${formatMediumDate(context, changed)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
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
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );
    final TextStyle valueStyle = theme.textTheme.bodyLarge!.copyWith(
      color: colors.onSurface,
      fontSize: 16,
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
        if (_orders.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.noOrders,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          ..._orders.map((Order order) => _orderCard(order, l10n)),
      ],
    );
  }

  Widget _orderCard(Order order, AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AppCard(
      onTap: () => _openOrder(order),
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
                  l10n.garmentQuantity(
                    garmentTypeLabel(l10n, order.garmentType),
                    formatNumber(context, order.quantity),
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${l10n.paidLabel}: ${formatNumber(context, order.paidAmount)}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Text(
                '${l10n.remainingLabel}: ${formatNumber(context, order.balance)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${l10n.deliveryLabel}: ${formatShortDate(context, order.deliveryDate)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
