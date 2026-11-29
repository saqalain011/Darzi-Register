import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/locale_store.dart';
import '../utils/haptics.dart';
import '../widgets/app_card.dart';
import '../widgets/app_spacing.dart';
import 'shop_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListWidth(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SettingsTile(
                icon: Icons.store_outlined,
                label: l10n.shopProfileTitle,
                onTap: () async {
                  await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => const ShopProfileScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _LanguageTile(colors: colors),
              const SizedBox(height: 12),
              _HapticsTile(
                colors: colors,
                onChanged: (bool value) async {
                  await Haptics.setEnabled(value);
                  if (mounted) setState(() {});
                  if (value) Haptics.selection();
                },
              ),
              const SizedBox(height: 12),
              _SettingsTile(
                icon: Icons.logout_outlined,
                label: l10n.logout,
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l10n.logoutTitle),
            content: Text(l10n.logoutMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelButton),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.logout),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    // TODO: placeholder until real Google/Firebase sign-out exists.
    await AuthService.signOut();
    if (context.mounted) {
      Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    }
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Text(label, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _HapticsTile extends StatelessWidget {
  const _HapticsTile({required this.colors, required this.onChanged});

  final ColorScheme colors;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return AppCard(
      child: Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          secondary: Icon(Icons.vibration_outlined, color: colors.primary),
          title: Text(l10n.vibrationFeedback, style: theme.textTheme.bodyLarge),
          value: Haptics.enabled,
          onChanged: onChanged,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.colors});

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale current =
        AppLocale.notifier.value ?? Localizations.localeOf(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _languageOption(
            context: context,
            title: l10n.english,
            preview: l10n.englishPreview,
            locale: const Locale('en'),
            current: current,
          ),
          const SizedBox(height: 8),
          _languageOption(
            context: context,
            title: l10n.urdu,
            preview: l10n.urduPreview,
            locale: const Locale('ur'),
            current: current,
          ),
        ],
      ),
    );
  }

  Widget _languageOption({
    required BuildContext context,
    required String title,
    required String preview,
    required Locale locale,
    required Locale current,
  }) {
    final bool selected = current.languageCode == locale.languageCode;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => AppLocale.set(locale),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check, color: colors.primary),
          ],
        ),
      ),
    );
  }
}
