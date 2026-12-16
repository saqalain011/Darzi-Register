import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/backup_service.dart';
import '../services/shop_photo.dart';
import '../services/shop_profile.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/shop_photo_sheet.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/form_width.dart';
import '../widgets/loading_button.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// First-run shop setup. Reuses the same fields and photo flow as the shop
/// profile screen; completing it marks setup as done and opens the dashboard.
class ShopSetupScreen extends StatefulWidget {
  const ShopSetupScreen({super.key});

  @override
  State<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends State<ShopSetupScreen> {
  static const ShopProfileStore _store = ShopProfileStore.instance;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  late final FocusNode _phoneFocusNode;

  ShopProfile _profile = const ShopProfile();
  bool _isSaving = false;
  bool _photoBusy = false;

  @override
  void initState() {
    super.initState();
    _phoneFocusNode = FocusNode()..addListener(_onPhoneFocusChanged);
    _load();
  }

  @override
  void dispose() {
    _phoneFocusNode.removeListener(_onPhoneFocusChanged);
    _phoneFocusNode.dispose();
    _shopNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _onPhoneFocusChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      final ShopProfile profile = await _store.load();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _shopNameController.text = profile.shopName;
        _phoneController.text = formatPhone(profile.mobile);
        _emailController.text = profile.email.isNotEmpty
            ? profile.email
            : AuthService.instance.email;
        _addressController.text = profile.address;
      });
    } catch (error) {
      debugPrint('Failed to load shop setup: $error');
    }
  }

  bool get _hasPhoto {
    if (_profile.photoPath.isEmpty) return false;
    return File(_profile.photoPath).existsSync();
  }

  ShopProfile _snapshot() => _profile.copyWith(
    shopName: _shopNameController.text.trim(),
    mobile: phoneDigits(_phoneController.text),
    email: _emailController.text.trim(),
    address: _addressController.text.trim(),
  );

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _isSaving = true);
    try {
      final ShopProfile profile = _snapshot();
      await _store.save(profile);
      await _store.setSetupDone(true);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
        (Route<dynamic> route) => false,
      );
    } catch (error) {
      debugPrint('Failed to finish shop setup: $error');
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
      final String path = await ShopPhotoService.instance.replace(
        source: source,
        oldPath: _profile.photoPath,
      );
      final ShopProfile updated = _profile.copyWith(photoPath: path);
      await _store.save(updated);
      if (!mounted) return;
      setState(() => _profile = updated);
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
    await _store.save(updated);
    if (!mounted) return;
    setState(() => _profile = updated);
    AppSnackbar.success(context, l10n.photoRemoved);
  }

  Future<void> _logOut() async {
    await AuthService.instance.signOut();
    await BackupService.instance.stop();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return PopScope<Object?>(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.setupTitle),
        ),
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
                      l10n.setupSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space2),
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
                                        AppIcons.camera,
                                        size: 32,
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
                    TextFormField(
                      controller: _shopNameController,
                      textInputAction: TextInputAction.next,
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
                        final bool valid = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim());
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
                        width: 180,
                        height: 48,
                        child: LoadingButton(
                          label: l10n.finishSetup,
                          isLoading: _isSaving,
                          onPressed: _save,
                        ),
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space2),
                    Center(
                      child: TextButton.icon(
                        onPressed: _isSaving ? null : _logOut,
                        icon: Icon(
                          AppIcons.logout,
                          size: DesignTokens.iconSize,
                        ),
                        label: Text(l10n.logoutRow),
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
