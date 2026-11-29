import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/database_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/shop_profile.dart';
import '../utils/haptics.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/form_width.dart';
import '../widgets/loading_button.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({super.key, this.store = const ShopProfileStore()});

  final ShopProfileStore store;

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  late final FocusNode _phoneFocusNode;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _phoneFocusNode = FocusNode()..addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _phoneFocusNode.dispose();
    _shopNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final ShopProfile profile = await widget.store.load();
      if (!mounted) return;
      setState(() {
        _shopNameController.text = profile.shopName;
        _phoneController.text = formatPhone(profile.mobile);
        _emailController.text = profile.email;
      });
    } catch (error) {
      debugPrint('Failed to load shop profile: $error');
    }
  }

  Future<void> _save() async {
    Haptics.light();
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.error();
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _isSaving = true);
    try {
      await widget.store.save(
        ShopProfile(
          shopName: _shopNameController.text.trim(),
          mobile: phoneDigits(_phoneController.text),
          email: _emailController.text.trim(),
        ),
      );
    } catch (error) {
      debugPrint('Failed to save shop profile: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, l10n.saveFailed);
      return;
    }
    if (!mounted) return;
    AppSnackbar.success(context, l10n.saved);
    Navigator.of(context).pop(true);
  }

  Future<void> _deleteAccount() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _DeleteAccountDialog(),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    try {
      await _database.deleteAllData();
      await widget.store.clear();
      await AuthService.deleteAccount();
    } catch (error) {
      debugPrint('Failed to delete account: $error');
      if (mounted) AppSnackbar.error(context, l10n.deleteFailed);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopProfileTitle)),
      body: SafeArea(
        child: FormWidth(
          child: Form(
            key: _formKey,
            child: AbsorbPointer(
              absorbing: _isSaving,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: <Widget>[
                  Text(
                    l10n.profileInformation,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _shopNameController,
                    decoration: InputDecoration(hintText: l10n.shopNameHint),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.nameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    focusNode: _phoneFocusNode,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    inputFormatters: <TextInputFormatter>[
                      const PhoneInputFormatter(),
                    ],
                    decoration: InputDecoration(
                      hintText:
                          _phoneFocusNode.hasFocus &&
                              _phoneController.text.isEmpty
                          ? l10n.mobileNumberFormatHint
                          : l10n.mobileNumberHint,
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) return null;
                      if (!isValidPhone(value)) return l10n.phoneRequired;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(hintText: l10n.emailHint),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final bool valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(value.trim());
                      return valid ? null : l10n.invalidEmail;
                    },
                  ),
                  const SizedBox(height: 24),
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
                  const SizedBox(height: 24),
                  Center(
                    child: SizedBox(
                      width: 180,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          side: BorderSide(color: theme.colorScheme.error),
                        ),
                        onPressed: _isSaving ? null : _deleteAccount,
                        child: Text(l10n.deleteAccount),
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

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.deleteAccountMessage),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l10n.deleteConfirmHint),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.error),
          onPressed: _controller.text.trim().toUpperCase() == 'DELETE'
              ? () {
                  Haptics.error();
                  Navigator.of(context).pop(true);
                }
              : null,
          child: Text(l10n.deleteButton),
        ),
      ],
    );
  }
}
