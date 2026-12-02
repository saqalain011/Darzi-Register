import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

/// Placeholder replaced by the premium dashboard in the next task.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(body: Center(child: Text(l10n.homeTab)));
  }
}
