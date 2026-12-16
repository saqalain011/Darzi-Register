import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/backup_service.dart';
import '../services/order_photo_service.dart';
import '../services/shop_photo.dart';
import '../services/shop_profile.dart';
import '../services/startup_cache.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/shop_photo_sheet.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/form_width.dart';
import '../widgets/loading_button.dart';
import 'login_screen.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({
    super.key,
    this.store = const ShopProfileStore(),
    this.photoService,
  });

  final ShopProfileStore store;
  final ShopPhotoService? photoService;

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  late final FocusNode _phoneFocusNode;

  ShopProfile _profile = const ShopProfile();
  bool _isSaving = false;
  bool _photoBusy = false;
  bool _dirty = false;

  ShopPhotoService get _photoService =>
      widget.photoService ?? ShopPhotoService.instance;

  bool get _hasPhoto {
    if (_profile.photoPath.isEmpty) return false;
    return File(_profile.photoPath).existsSync();
  }

  void _onPhoneFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _phoneFocusNode = FocusNode()..addListener(_onPhoneFocusChanged);
    for (final TextEditingController controller in <TextEditingController>[
      _shopNameController,
      _phoneController,
      _emailController,
      _addressController,
    ]) {
      controller.addListener(_updateDirty);
    }
    _load();
  }

  @override
  void dispose() {
    _phoneFocusNode.removeListener(_onPhoneFocusChanged);
    _phoneFocusNode.dispose();
    for (final TextEditingController controller in <TextEditingController>[
      _shopNameController,
      _phoneController,
      _emailController,
      _addressController,
    ]) {
      controller.removeListener(_updateDirty);
      controller.dispose();
    }
    super.dispose();
  }

  ShopProfile _snapshot() => ShopProfile(
    shopName: _shopNameController.text.trim(),
    mobile: phoneDigits(_phoneController.text),
    email: _emailController.text.trim(),
    address: _addressController.text.trim(),
    ownerName: _profile.ownerName,
    photoPath: _profile.photoPath,
    openingTime: _profile.openingTime,
    closingTime: _profile.closingTime,
  );

  void _updateDirty() {
    if (!mounted) return;
    final bool dirty = _snapshot() != _profile;
    if (dirty != _dirty) setState(() => _dirty = dirty);
  }

  Future<void> _load() async {
    try {
      final ShopProfile profile = await widget.store.load();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _shopNameController.text = profile.shopName;
        _phoneController.text = formatPhone(profile.mobile);
        _emailController.text = profile.email;
        _addressController.text = profile.address;
        _dirty = false;
      });
    } catch (error) {
      debugPrint('Failed to load shop profile: $error');
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _isSaving = true);
    try {
      final ShopProfile profile = _snapshot();
      await widget.store.save(profile);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _dirty = false;
        _isSaving = false;
      });
      AppSnackbar.success(context, l10n.saved);
      Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Failed to save shop profile: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, l10n.shopSaveFailed);
    }
  }

  Future<void> _editPhoto() async {
    if (!mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showShopPhotoSheet(
      context: context,
      hasPhoto: _profile.photoPath.isNotEmpty,
      onPick: (ImageSource source) => _replacePhoto(source, l10n),
      onRemove: () => _removePhoto(l10n),
    );
  }

  Future<void> _replacePhoto(ImageSource source, AppLocalizations l10n) async {
    if (!mounted) return;
    setState(() => _photoBusy = true);
    try {
      final String path = await _photoService.replace(
        source: source,
        oldPath: _profile.photoPath,
      );
      final ShopProfile updated = _profile.copyWith(photoPath: path);
      await widget.store.save(updated);
      if (!mounted) return;
      setState(() {
        _profile = updated;
        _dirty = _snapshot() != updated;
      });
    } on ShopPhotoCancelled {
      if (mounted) AppSnackbar.info(context, l10n.photoCancelled);
    } on ShopPhotoDenied {
      if (mounted) AppSnackbar.error(context, l10n.photoPermissionDenied);
    } catch (error) {
      debugPrint('Failed to save shop photo: $error');
      if (mounted) AppSnackbar.error(context, l10n.photoSaveFailed);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _removePhoto(AppLocalizations l10n) async {
    await ShopProfileStore.deletePhotoFile(_profile.photoPath);
    final ShopProfile updated = _profile.copyWith(photoPath: '');
    await widget.store.save(updated);
    if (!mounted) return;
    setState(() => _profile = updated);
    AppSnackbar.success(context, l10n.photoRemoved);
  }

  Future<void> _clearPreferencesExceptLocaleAndTheme() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    const Set<String> keep = <String>{'app_locale', 'app_theme_mode'};
    for (final String key in prefs.getKeys().toList()) {
      if (!keep.contains(key)) await prefs.remove(key);
    }
  }

  Future<void> _deleteAccount() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const _DeleteAccountDialog(),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    // Stop the background backup first: nothing may re-upload the backup
    // while the account is being deleted.
    await BackupService.instance.stop();

    // Remote data goes first: when any of this fails, local data is untouched.
    try {
      await BackupService.instance.deleteRemoteBackup();
      await AuthService.instance.deleteAccount();
    } catch (error) {
      debugPrint('Failed to delete the account: $error');
      // The account still exists, so the backup may run again.
      await BackupService.instance.start();
      if (mounted) AppSnackbar.error(context, l10n.deleteFailed);
      return;
    }

    try {
      await _database.deleteAllData();
      StartupCache.clear();
      // Photo rows are gone; remove their files too.
      await OrderPhotoService.instance.cleanupOrphanFolders(const <int>{});
      await _clearPreferencesExceptLocaleAndTheme();
      await widget.store.clear();
      await BackupService.instance.clearLocalBackupState();
    } catch (error) {
      debugPrint('Failed to wipe local data: $error');
      if (mounted) AppSnackbar.error(context, l10n.deleteFailed);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  Future<bool> _confirmDiscard() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.discardChangesTitle),
        content: Text(l10n.discardChangesMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discardChanges),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final NavigatorState navigator = Navigator.of(context);
        if (await _confirmDiscard() && mounted) navigator.pop();
      },
      child: Scaffold(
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
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          GestureDetector(
                            onTap: _photoBusy ? null : _editPhoto,
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.surfaceContainerHighest,
                                image: _hasPhoto
                                    ? DecorationImage(
                                        image: FileImage(
                                          File(_profile.photoPath),
                                        ),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: !_hasPhoto
                                  ? Center(
                                      child: Icon(
                                        AppIcons.shop,
                                        size: 36,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          TextButton(
                            onPressed: _photoBusy ? null : _editPhoto,
                            child: Text(l10n.changePhoto),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space2),
                    Text(
                      l10n.profileInformation,
                      style: DesignTokens.sectionLabel(colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: DesignTokens.space2),
                    TextFormField(
                      controller: _shopNameController,
                      decoration: InputDecoration(labelText: l10n.shopNameHint),
                      validator: (String? value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.length < 2) return l10n.nameRequired;
                        return null;
                      },
                    ),
                    const SizedBox(height: DesignTokens.space2),
                    TextFormField(
                      controller: _phoneController,
                      focusNode: _phoneFocusNode,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      inputFormatters: <TextInputFormatter>[
                        const PhoneInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.mobileNumberHint,
                        hintText:
                            _phoneFocusNode.hasFocus &&
                                _phoneController.text.isEmpty
                            ? l10n.mobileNumberFormatHint
                            : null,
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) return null;
                        if (!isValidPhone(value)) return l10n.phoneRequired;
                        return null;
                      },
                    ),
                    const SizedBox(height: DesignTokens.space2),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: l10n.emailHint),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final bool valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(value.trim());
                        return valid ? null : l10n.invalidEmail;
                      },
                    ),
                    const SizedBox(height: DesignTokens.space2),
                    TextFormField(
                      controller: _addressController,
                      minLines: 2,
                      maxLines: 3,
                      decoration: InputDecoration(labelText: l10n.addressLabel),
                    ),
                    const SizedBox(height: DesignTokens.space3),
                    Center(
                      child: SizedBox(
                        width: 140,
                        height: 48,
                        child: LoadingButton(
                          label: l10n.saveButton,
                          isLoading: _isSaving,
                          onPressed: _save,
                        ),
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space3),
                    Center(
                      child: SizedBox(
                        width: 190,
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.error,
                            side: BorderSide(color: colors.error),
                          ),
                          onPressed: _isSaving ? null : _deleteAccount,
                          icon: Icon(
                            AppIcons.delete,
                            size: DesignTokens.iconSize,
                          ),
                          label: Text(l10n.deleteAccount),
                        ),
                      ),
                    ),
                  ],
                ),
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
    final bool canConfirm = _controller.text.trim().toUpperCase() == 'DELETE';

    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.deleteAccountMessage),
          const SizedBox(height: DesignTokens.space2),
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
          onPressed: canConfirm ? () => Navigator.of(context).pop(true) : null,
          child: Text(l10n.deleteButton),
        ),
      ],
    );
  }
}
