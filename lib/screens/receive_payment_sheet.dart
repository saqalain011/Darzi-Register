import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/order.dart';

/// Placeholder for the payment flow implemented in the next task.
class ReceivePaymentSheet extends StatelessWidget {
  const ReceivePaymentSheet({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          AppLocalizations.of(context).receivePaymentAction,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
