import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../db/database_helper.dart';
import '../features/orders/orders_logic.dart';
import '../features/orders/orders_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/order_photo.dart';
import '../models/payment.dart';
import '../services/order_photo_service.dart';
import '../services/shop_profile.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import '../utils/whatsapp.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/order_status_colors.dart';
import '../widgets/order_status_sheet.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/add_payment_sheet.dart';
import '../widgets/app_spacing.dart';
import '../widgets/full_screen_loader.dart';
import '../widgets/info_row.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/order_photo_strip.dart';
import 'add_order_screen.dart';
import 'customer_detail_screen.dart';
import 'order_photo_viewer_screen.dart';
import 'receive_payment_sheet.dart';

/// Shows one order with its customer, status control, balance and payments.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.order});

  final Order order;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final OrdersRepository _repository = OrdersRepository();
  final OrderPhotoService _photoService = OrderPhotoService.instance;

  late Order _order;
  List<Payment> _payments = <Payment>[];
  List<OrderPhoto> _photos = <OrderPhoto>[];
  List<String> _photoPaths = <String>[];
  Customer? _customer;
  bool _isLoading = true;
  bool _isUpdatingStatus = false;
  bool _isDeletingOrder = false;
  bool _isPickingPhoto = false;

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
    // Photo files are optional: a missing folder never blocks the page.
    await _reloadPhotos();
  }

  /// Absolute paths for the stored photo names.
  Future<List<String>> _photoPathsFor(
    int orderId,
    List<OrderPhoto> photos,
  ) async {
    final List<File> files = await Future.wait(
      photos.map(
        (OrderPhoto photo) => _photoService.fileFor(orderId, photo.fileName),
      ),
    );
    return files.map((File file) => file.path).toList();
  }

  /// Re-reads the photos after an add or delete, without showing a loader.
  Future<void> _reloadPhotos() async {
    final int? id = _order.id;
    if (id == null) return;
    try {
      final List<OrderPhoto> photos = await _repository.photos(id);
      final List<String> paths = await _photoPathsFor(id, photos);
      if (!mounted) return;
      setState(() {
        _photos = photos;
        _photoPaths = paths;
        _order = _order.copyWith(photoCount: photos.length);
      });
    } catch (error) {
      debugPrint('Failed to reload order photos: $error');
    }
  }

  /// Picks one photo and saves it to this order.
  Future<void> _addPhoto() async {
    final int? id = _order.id;
    if (id == null || _isPickingPhoto) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_photos.length >= OrderPhotoService.maxPhotos) {
      AppSnackbar.info(context, l10n.photoLimitReached);
      return;
    }

    final ImageSource? source = await showOrderPhotoSourceSheet(context);
    if (source == null || !mounted) return;

    setState(() => _isPickingPhoto = true);
    String? tempPath;
    try {
      tempPath = await _photoService.pickTempPhoto(source);
      await _repository.addPhoto(id, tempPath);
      tempPath = null;
      await _reloadPhotos();
    } on OrderPhotoCancelled {
      if (mounted) AppSnackbar.info(context, l10n.photoCancelled);
    } on OrderPhotoDenied {
      if (mounted) AppSnackbar.error(context, l10n.photoPermissionDenied);
    } on OrderPhotoLimitReached {
      if (mounted) AppSnackbar.info(context, l10n.photoLimitReached);
    } on Object catch (error) {
      debugPrint('Could not add order photo: $error');
      if (mounted) AppSnackbar.error(context, l10n.photoSaveFailed);
    } finally {
      if (tempPath != null) {
        await _photoService.deleteTempFiles(<String>[tempPath]);
      }
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  /// Opens the full-screen viewer; deletion happens inside it.
  Future<void> _openPhoto(int index) async {
    if (_photoPaths.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => OrderPhotoViewerScreen(
          paths: List<String>.of(_photoPaths),
          initialIndex: index,
          onDelete: _deletePhoto,
        ),
      ),
    );
    await _reloadPhotos();
  }

  /// Deletes one stored photo and its file.
  ///
  /// The viewer keeps the original index list, so this method does not reload
  /// here; the card refreshes silently when the viewer closes.
  Future<bool> _deletePhoto(int index) async {
    if (index < 0 || index >= _photos.length) return false;
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      await _repository.removePhoto(_photos[index]);
      if (mounted) AppSnackbar.success(context, l10n.photoDeleted);
      return true;
    } catch (error) {
      debugPrint('Could not delete order photo: $error');
      if (mounted) AppSnackbar.error(context, l10n.photoSaveFailed);
      return false;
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

  /// Opens the shared status sheet; Delivered with a balance asks how to
  /// handle the remaining khata.
  Future<void> _changeStatus() async {
    final int? id = _order.id;
    if (id == null) return;
    final String? status = await showOrderStatusSheet(
      context,
      current: _order.status,
    );
    if (status == null || status == _order.status || !mounted) return;

    if (status == OrderStatus.delivered && _order.balance > 0) {
      final bool? handled = await _showDeliverySheet();
      if (handled != true || !mounted) return;
      await _reloadOrderAndPayments();
      return;
    }

    setState(() => _isUpdatingStatus = true);
    try {
      await _repository.setStatus(_order, status);
      await _reloadOrderAndPayments();
      if (!mounted) return;
      setState(() => _isUpdatingStatus = false);
      AppSnackbar.success(context, AppLocalizations.of(context).statusUpdated);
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

  /// Shown when an order with a balance is marked Delivered.
  Future<bool?> _showDeliverySheet() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return showModalBottomSheet<bool>(
      context: context,
      builder: (BuildContext context) {
        final ColorScheme colors = Theme.of(context).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Text(
                  l10n.deliveryTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_photoPaths.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                  child: Row(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(_photoPaths.first),
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          cacheWidth: 168,
                          gaplessPlayback: true,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stack,
                              ) => const SizedBox(width: 56, height: 56),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              _order.customerName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              garmentTypeLabel(l10n, _order.garmentType),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                            Text(
                              l10n.photosCount(_photoPaths.length),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ListTile(
                leading: Icon(AppIcons.cash, color: colors.primary),
                title: Text(l10n.receivePaymentAndDeliver),
                subtitle: Text('Rs ${formatWesternNumber(_order.balance)}'),
                onTap: () async {
                  final bool paid = await _receiveAndDeliver();
                  if (context.mounted) Navigator.of(context).pop(paid);
                },
              ),
              ListTile(
                leading: Icon(AppIcons.check, color: colors.primary),
                title: Text(l10n.deliverOnly),
                onTap: () async {
                  final bool done = await _deliverOnly();
                  if (context.mounted) Navigator.of(context).pop(done);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _receiveAndDeliver() async {
    final int? id = _order.id;
    if (id == null) return false;
    try {
      await _repository.receivePaymentAndDeliver(
        _order,
        _order.balance,
        dateOnly(DateTime.now()),
        AppLocalizations.of(context).paidAtDelivery,
      );
      if (mounted) {
        AppSnackbar.success(
          context,
          AppLocalizations.of(context).paymentAndDeliverySuccess,
        );
      }
      return true;
    } catch (error) {
      debugPrint('Failed to receive and deliver: $error');
      return false;
    }
  }

  Future<bool> _deliverOnly() async {
    final int? id = _order.id;
    if (id == null) return false;
    try {
      await _repository.markDelivered(id);
      if (mounted) {
        AppSnackbar.success(
          context,
          AppLocalizations.of(context).deliveryOnlySuccess,
        );
      }
      return true;
    } catch (error) {
      debugPrint('Failed to deliver: $error');
      return false;
    }
  }

  Future<void> _notifyReady() async {
    final ShopProfile shop = ShopProfileStore.notifier.value;
    final String name = _customer?.name ?? _order.customerName ?? '';
    final String message = AppLocalizations.of(context).readyMessage(
      name,
      garmentTypeLabel(AppLocalizations.of(context), _order.garmentType),
      '#${_order.id ?? 0}',
      shop.shopName.trim().isEmpty ? '' : '— ${shop.shopName.trim()}',
      '',
    );
    final String? phone = _customer?.phone ?? _order.customerPhone;
    if (phone == null || phone.isEmpty) return;
    await openWhatsApp(context, phone, message);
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
      await _repository.deleteOrder(id);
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
      builder: (_) => ReceivePaymentSheet(
        orders: <Order>[_order],
        customers: _customer == null ? <Customer>[] : <Customer>[_customer!],
        savePayment: _savePayment,
        initialOrder: _order,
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
      await _repository.savePayment(payment);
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
      await _repository.deletePayment(id);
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

  /// Edit/delete options for one payment row.
  Future<void> _showPaymentActions(Payment payment) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? action = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.editPayment),
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(l10n.deleteButton),
              onTap: () => Navigator.of(context).pop('delete'),
            ),
          ],
        ),
      ),
    );
    if (action == 'delete') {
      await _deletePaymentWithConfirmation(payment);
      return;
    }
    if (action == 'edit') await _editPayment(payment);
  }

  Future<void> _editPayment(Payment payment) async {
    final int? orderId = _order.id;
    if (orderId == null) return;
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddPaymentSheet(
        orderId: orderId,
        customerId: _order.customerId,
        remaining: _order.balance + payment.amount,
        payment: payment,
        onSave: _savePayment,
      ),
    );
    if (saved == true) await _reloadOrderAndPayments();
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
        title: GestureDetector(
          onTap: _isLoading ? null : _openCustomer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                order.id == null
                    ? l10n.orderDetailsTitle
                    : '${l10n.orderDetailsTitle} #${order.id}',
                style: theme.textTheme.titleMedium,
              ),
              if (!_isLoading &&
                  (_customer?.name ?? order.customerName ?? '').isNotEmpty)
                Text(
                  _customer?.name ?? order.customerName ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            onSelected: (String value) {
              if (value == 'edit') _editOrder();
              if (value == 'delete') _deleteOrder();
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'edit',
                enabled: !_isLoading,
                child: Text(l10n.editButton),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                enabled: !_isLoading,
                child: Text(l10n.deleteButton),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: !_isLoading && _order.balance <= 0
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 8),
              child: SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _openAddPayment,
                  icon: Icon(AppIcons.cash, size: 18),
                  label: Text(l10n.receivePaymentAction),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.fieldRadius,
                      ),
                    ),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 24,
                    ),
                  ),
                ),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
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
              _buildPhotosCard(context, l10n),
              const SizedBox(height: 12),
              _buildStatusCard(context, order, l10n),
              const SizedBox(height: 12),
              _buildBalanceCard(context, order, l10n),
              const SizedBox(height: 12),
              _buildPaymentsCard(context, payments, l10n),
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

  /// Cloth photos with an add tile and the full-screen viewer.
  Widget _buildPhotosCard(BuildContext context, AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(AppIcons.gallery, size: 20, color: colors.primary),
              const SizedBox(width: 8),
              Text(l10n.orderPhotosTitle, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          if (_photoPaths.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 12),
              child: Text(
                l10n.noOrderPhotos,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          OrderPhotoStrip(
            paths: _photoPaths,
            onOpen: _photoPaths.isEmpty ? null : _openPhoto,
            onAdd: _isPickingPhoto ? null : _addPhoto,
          ),
        ],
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
            label: l10n.itemsCountLabel,
            value: formatNumber(context, order.quantity),
          ),
          InfoRow(
            label: l10n.orderDateLabel,
            value: formatMediumDate(context, order.createdAt),
          ),
          InfoRow(
            label: l10n.deliveryDateLabel,
            value: formatMediumDate(context, order.deliveryDate),
          ),
          if (order.status != OrderStatus.delivered &&
              order.hasDeliveryDate &&
              dateOnly(order.deliveryDate).isBefore(dateOnly(DateTime.now())))
            Text(
              l10n.overdueShort,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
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
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.statusLabel,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 8),
          if (!_isLoading && !_isUpdatingStatus)
            OutlinedButton.icon(
              onPressed: _changeStatus,
              icon: Icon(AppIcons.check, size: 18),
              label: Text(l10n.statusChangeTitle),
            ),
          if (_isUpdatingStatus) ...<Widget>[
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
          if (!_isLoading && order.status == OrderStatus.ready) ...<Widget>[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _notifyReady,
              icon: Icon(AppIcons.whatsapp, size: 18),
              label: Text(l10n.notifyReady),
            ),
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
    final ColorScheme colors = theme.colorScheme;
    final Color balanceColor = order.balance > 0
        ? colors.error
        : OrderStatusColors.of(context).readyText;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.balanceLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          InfoRow(
            label: l10n.priceLabel,
            value: 'Rs ${formatWesternNumber(order.price)}',
          ),
          InfoRow(
            label: l10n.paidLabel,
            value: 'Rs ${formatWesternNumber(order.paidAmount)}',
          ),
          Row(
            children: <Widget>[
              Text(l10n.remainingLabel, style: theme.textTheme.bodyMedium),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.balance <= 0
                      ? l10n.clearedLabel
                      : 'Rs ${formatWesternNumber(order.balance)}',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: balanceColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(99)),
            child: Container(
              height: 4,
              color: colors.surfaceContainerHighest,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: paymentProgress(order),
                child: Container(color: colors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Payments list with swipe/long-press delete.
  Widget _buildPaymentsCard(
    BuildContext context,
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
            ...payments.asMap().entries.map(
              (MapEntry<int, Payment> entry) => _buildPaymentTile(
                context,
                entry.value,
                l10n,
                isAdvance: entry.key == payments.length - 1,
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
    AppLocalizations l10n, {
    bool isAdvance = false,
  }) {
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
          title: Row(
            children: <Widget>[
              Text(
                'Rs ${formatWesternNumber(payment.amount)}',
                style: theme.textTheme.titleMedium,
              ),
              if (isAdvance) ...<Widget>[
                const SizedBox(width: 8),
                Text(
                  l10n.advanceLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(subtitle),
          onTap: () => _showPaymentActions(payment),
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
