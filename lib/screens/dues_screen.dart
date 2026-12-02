import 'package:flutter/material.dart';

import '../features/customers/customers_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../widgets/app_spacing.dart';
import '../widgets/customer_tile.dart';

/// Full list of customers with a positive balance.
class DuesScreen extends StatefulWidget {
  const DuesScreen({super.key, this.customers});

  final List<Customer>? customers;

  @override
  State<DuesScreen> createState() => _DuesScreenState();
}

class _DuesScreenState extends State<DuesScreen> {
  final CustomersRepository _repository = CustomersRepository();
  List<Customer> _customers = <Customer>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.customers != null) {
      _customers = widget.customers!;
      _isLoading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final List<Customer> customers = await _repository.fetchAll();
      if (!mounted) return;
      setState(() {
        _customers = customers;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load dues: $error');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Customer> dues =
        _customers.where((Customer customer) => customer.due > 0).toList()
          ..sort((Customer a, Customer b) => b.due.compareTo(a.due));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moneyToCollect)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : dues.isEmpty
            ? ListView(
                children: <Widget>[
                  SizedBox(height: MediaQuery.of(context).size.height / 3),
                  Center(
                    child: Text(
                      l10n.nothingToCollect,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: dues.length,
                itemBuilder: (BuildContext context, int index) {
                  final Customer customer = dues[index];
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.listHorizontalPadding,
                      end: AppSpacing.listHorizontalPadding,
                      bottom: 8,
                    ),
                    child: CustomerTile(
                      customer: customer,
                      onTap: () => Navigator.of(context).pop(customer),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
