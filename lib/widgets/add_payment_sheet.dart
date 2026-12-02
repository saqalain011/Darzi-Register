import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/payment.dart';
import '../utils/formatters.dart';
import 'app_snackbar.dart';
import 'form_width.dart';
import 'loading_button.dart';

/// Bottom sheet used to record one payment.
///
/// Shared by Order Detail and the dashboard's Receive payment flow.
class AddPaymentSheet extends StatefulWidget {
  const AddPaymentSheet({
    super.key,
    required this.orderId,
    required this.customerId,
    required this.remaining,
    required this.onSave,
  });

  final int orderId;
  final int customerId;
  final double remaining;
  final Future<bool> Function(Payment payment) onSave;

  @override
  State<AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends State<AddPaymentSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late DateTime _paidOn;
  bool _isSaving = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    _paidOn = dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static String? _valueOrNull(String text) {
    final String value = text.trim();
    return value.isEmpty ? null : value;
  }

  /// Opens the calendar and stores the payment date.
  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paidOn,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;

    setState(() => _paidOn = dateOnly(picked));
    field.didChange(_paidOn);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final double amount = double.tryParse(_amountController.text.trim()) ?? 0;
    setState(() {
      _isSaving = true;
      _saveFailed = false;
    });

    final bool saved = await widget.onSave(
      Payment(
        orderId: widget.orderId,
        customerId: widget.customerId,
        amount: amount,
        paidOn: _paidOn,
        note: _valueOrNull(_noteController.text),
      ),
    );
    if (!mounted) return;

    if (saved) {
      Navigator.of(context).pop(true);
      return;
    }

    // Failed: keep the sheet open and report the error.
    setState(() {
      _isSaving = false;
      _saveFailed = true;
    });
    AppSnackbar.error(context, AppLocalizations.of(context).savePaymentFailed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      // Do not close the sheet with the back button while saving.
      canPop: !_isSaving,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Form(
            key: _formKey,
            child: FormWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AbsorbPointer(
                    absorbing: _isSaving,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l10n.addPaymentButton,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.remainingLabel}: '
                          '${formatNumber(context, widget.remaining)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _amountController,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.paymentAmountLabel,
                          ),
                          validator: (String? value) {
                            final double? amount = double.tryParse(
                              value?.trim() ?? '',
                            );
                            if (amount == null || amount <= 0) {
                              return l10n.amountRequired;
                            }
                            if (amount > widget.remaining) {
                              return l10n.amountTooHigh;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        FormField<DateTime>(
                          initialValue: _paidOn,
                          builder: (FormFieldState<DateTime> field) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: _isSaving ? null : () => _pickDate(field),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: l10n.paymentDateLabel,
                                  suffixIcon: const Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                ),
                                child: Text(formatMediumDate(context, _paidOn)),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _noteController,
                          minLines: 1,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: l10n.paymentNoteLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_saveFailed) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      l10n.savePaymentFailed,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Compact centered save button.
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
      ),
    );
  }
}
