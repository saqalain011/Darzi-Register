import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';
import '../utils/formatters.dart';
import 'app_spacing.dart';
import 'count_stepper.dart';
import 'order_status_chip.dart';
import 'remarks_field.dart';

/// Shared order fields used by wizard step 3 and the standalone order screen.
class OrderForm extends StatefulWidget {
  const OrderForm({super.key, this.initialOrder, this.showAdvance = true});

  final Order? initialOrder;

  /// Advance is only entered when an order is first created.
  final bool showAdvance;

  @override
  OrderFormState createState() => OrderFormState();
}

class OrderFormState extends State<OrderForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _advanceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final FocusNode _priceFocusNode = FocusNode();
  final FocusNode _advanceFocusNode = FocusNode();
  final FocusNode _notesFocusNode = FocusNode();
  final Map<String, FocusNode> _popupFocus = <String, FocusNode>{};

  String? _garmentType;
  late int _quantity;
  late DateTime _deliveryDate;
  String _status = OrderStatus.pending;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    final Order? order = widget.initialOrder;
    _garmentType = order?.garmentType;
    _quantity = order?.quantity ?? 1;
    _deliveryDate = dateOnly(
      order?.deliveryDate ?? DateTime.now().add(const Duration(days: 7)),
    );
    _status = order?.status ?? OrderStatus.pending;
    _priceController.text = order == null ? '' : _amountText(order.price);
    _notesController.text = order?.notes ?? '';
  }

  @override
  void dispose() {
    _priceController.dispose();
    _advanceController.dispose();
    _notesController.dispose();
    _priceFocusNode.dispose();
    _advanceFocusNode.dispose();
    _notesFocusNode.dispose();
    for (final FocusNode node in _popupFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  static String _amountText(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  void _markTouched() {
    if (_touched) return;
    setState(() => _touched = true);
  }

  /// True when the user did not change any order field.
  bool get isUntouched => !_touched;

  double get price => double.tryParse(_priceController.text.trim()) ?? 0;
  double get advance => widget.showAdvance
      ? double.tryParse(_advanceController.text.trim()) ?? 0
      : 0;

  bool validate() {
    final Set<FormFieldState<Object?>> invalid =
        _formKey.currentState?.validateGranularly() ??
        <FormFieldState<Object?>>{};
    if (invalid.isNotEmpty) {
      final BuildContext context = invalid.first.context;
      if (context.mounted) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: 0.35,
        );
      }
    }
    return invalid.isEmpty;
  }

  Order buildOrder({required int customerId}) {
    return Order(
      id: widget.initialOrder?.id,
      customerId: customerId,
      garmentType: _garmentType ?? GarmentType.shalwarKameez,
      quantity: _quantity,
      price: price,
      deliveryDate: _deliveryDate,
      status: _status,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: widget.initialOrder?.createdAt ?? DateTime.now(),
    );
  }

  Future<void> _pickDeliveryDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    _markTouched();
    setState(() => _deliveryDate = dateOnly(picked));
  }

  FocusNode _focus(String key) => _popupFocus.putIfAbsent(
    key,
    () => FocusNode()..addListener(() => setState(() {})),
  );

  Future<void> _showOptionPopup(
    BuildContext fieldContext,
    String key,
    String label,
    List<String> options,
    String Function(String code) labelFor,
    String? selected,
    ValueChanged<String> onSelected,
  ) async {
    final RenderObject? renderObject = fieldContext.findRenderObject();
    if (renderObject is! RenderBox) return;

    final ColorScheme colors = Theme.of(context).colorScheme;
    final Rect rect =
        renderObject.localToGlobal(Offset.zero) & renderObject.size;
    final Size screen = MediaQuery.sizeOf(context);
    const double itemHeight = 48;
    final double maxHeight = (options.length * itemHeight).clamp(
      0.0,
      itemHeight * 5,
    );
    final bool below =
        screen.height - rect.bottom - 8 >= maxHeight || rect.top < maxHeight;
    final double top = below ? rect.bottom + 4 : rect.top - maxHeight - 4;
    final RelativeRect position = RelativeRect.fromLTRB(
      rect.left,
      top.clamp(8.0, screen.height - maxHeight - 8),
      screen.width - rect.right,
      8,
    );

    final String? chosen = await showMenu<String>(
      context: context,
      position: position,
      color: colors.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.popupRadius),
        side: BorderSide(color: colors.outlineVariant),
      ),
      constraints: BoxConstraints(
        minWidth: rect.width,
        maxWidth: rect.width,
        maxHeight: maxHeight,
      ),
      items: options
          .map(
            (String code) => PopupMenuItem<String>(
              value: code,
              height: itemHeight,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      labelFor(code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected == code
                            ? colors.primary
                            : colors.onSurface,
                        fontWeight: selected == code
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (selected == code)
                    Icon(Icons.check, size: 18, color: colors.primary),
                ],
              ),
            ),
          )
          .toList(),
    );

    if (chosen == null || !mounted) return;
    _markTouched();
    onSelected(chosen);
  }

  Widget _popupField({
    required String key,
    required String label,
    required String? value,
    required List<String> options,
    required String Function(String code) labelFor,
    required ValueChanged<String> onSelected,
    String? Function(String?)? validator,
  }) {
    final FocusNode node = _focus(key);
    return FormField<String>(
      initialValue: value,
      validator: validator,
      builder: (FormFieldState<String> field) => Builder(
        builder: (BuildContext fieldContext) => Focus(
          focusNode: node,
          child: InkWell(
            onTap: () {
              node.requestFocus();
              _showOptionPopup(
                fieldContext,
                key,
                label,
                options,
                labelFor,
                value,
                (String code) {
                  field.didChange(code);
                  onSelected(code);
                },
              );
            },
            child: InputDecorator(
              isFocused: node.hasFocus,
              decoration: InputDecoration(
                labelText: label,
                errorText: field.errorText,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
              child: Text(
                value == null ? '' : labelFor(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double remaining = price - advance;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _popupField(
            key: 'garment',
            label: l10n.garmentTypeLabel,
            value: _garmentType,
            options: GarmentType.values,
            labelFor: (String code) => garmentTypeLabel(l10n, code),
            onSelected: (String code) => setState(() => _garmentType = code),
            validator: (String? value) =>
                value == null || value.isEmpty ? l10n.garmentRequired : null,
          ),
          SizedBox(height: AppSpacing.fieldGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: CountStepper(
                  label: l10n.quantityLabel,
                  value: _quantity,
                  min: 1,
                  max: 99,
                  onChanged: (int value) {
                    _markTouched();
                    setState(() => _quantity = value);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.columnGap),
              Expanded(
                child: InkWell(
                  onTap: _pickDeliveryDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.deliveryDateLabel,
                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(formatShortDate(context, _deliveryDate)),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.fieldGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: _priceController,
                  focusNode: _priceFocusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  textAlign: TextAlign.start,
                  textInputAction: widget.showAdvance
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onFieldSubmitted: (_) {
                    if (widget.showAdvance) {
                      _advanceFocusNode.requestFocus();
                    } else {
                      FocusManager.instance.primaryFocus?.unfocus();
                    }
                  },
                  decoration: InputDecoration(labelText: l10n.totalAmountLabel),
                  onChanged: (_) {
                    _markTouched();
                    setState(() {});
                  },
                  validator: (String? value) {
                    if (price <= 0) return l10n.priceRequired;
                    return null;
                  },
                ),
              ),
              if (widget.showAdvance) ...<Widget>[
                const SizedBox(width: AppSpacing.columnGap),
                Expanded(
                  child: TextFormField(
                    controller: _advanceController,
                    focusNode: _advanceFocusNode,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    textAlign: TextAlign.start,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _notesFocusNode.requestFocus(),
                    decoration: InputDecoration(labelText: l10n.advanceLabel),
                    onChanged: (_) {
                      _markTouched();
                      setState(() {});
                    },
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) return null;
                      if (advance > price) return l10n.advanceTooHigh;
                      return null;
                    },
                  ),
                ),
              ],
            ],
          ),
          if (widget.showAdvance && price > 0) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              l10n.remainingAmount(formatNumber(context, remaining)),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          SizedBox(height: AppSpacing.fieldGap),
          _popupField(
            key: 'status',
            label: l10n.statusLabel,
            value: _status,
            options: OrderStatus.values,
            labelFor: (String code) => orderStatusLabel(l10n, code),
            onSelected: (String code) => setState(() => _status = code),
          ),
          SizedBox(height: AppSpacing.fieldGap),
          RemarksField(
            label: l10n.moreInstructionsLabel,
            controller: _notesController,
            focusNode: _notesFocusNode,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) =>
                FocusManager.instance.primaryFocus?.unfocus(),
          ),
        ],
      ),
    );
  }
}
