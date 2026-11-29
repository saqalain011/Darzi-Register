import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/locale_store.dart';
import '../services/shop_photo.dart';
import '../services/shop_profile.dart';
import '../services/theme_mode_store.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/app_segmented.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/group_entrance.dart';
import '../ui/design/grouped_card.dart';
import '../ui/design/hero_header.dart';
import '../ui/design/section_label.dart';
import '../ui/design/settings_row.dart';
import '../ui/design/shop_photo_sheet.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/app_snackbar.dart';
import 'shop_profile_screen.dart';

/// Premium Settings tab: shop, preferences, data, about and account.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const ShopProfileStore _store = ShopProfileStore();

  PackageInfo? _packageInfo;
  bool _photoBusy = false;

  @override
  void initState() {
    super.initState();
    _store.load();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final PackageInfo info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _packageInfo = info);
    } catch (error) {
      debugPrint('Failed to read package info: $error');
    }
  }

  ImageProvider? _heroPhoto(ShopProfile profile) {
    final String path = profile.photoPath;
    if (path.isEmpty) return null;
    final File file = File(path);
    if (!file.existsSync()) return null;
    return FileImage(file);
  }

  String _heroSubtitle(ShopProfile profile) {
    final String address = profile.address.trim();
    if (address.isEmpty) return '';
    return address.split(RegExp(r'[\r\n]')).first;
  }

  Future<void> _openShopProfile() async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => ShopProfileScreen(store: _store)),
    );
    if (changed == true) await _store.load();
  }

  Future<void> _editPhoto(ShopProfile profile) async {
    if (!mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showShopPhotoSheet(
      context: context,
      hasPhoto: profile.photoPath.isNotEmpty,
      onPick: (ImageSource source) => _replacePhoto(profile, source, l10n),
      onRemove: () => _removePhoto(profile, l10n),
    );
  }

  Future<void> _replacePhoto(
    ShopProfile profile,
    ImageSource source,
    AppLocalizations l10n,
  ) async {
    if (!mounted) return;
    setState(() => _photoBusy = true);
    try {
      final String path = await ShopPhotoService.instance.replace(
        source: source,
        oldPath: profile.photoPath,
      );
      await _store.save(profile.copyWith(photoPath: path));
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

  Future<void> _removePhoto(ShopProfile profile, AppLocalizations l10n) async {
    await ShopProfileStore.deletePhotoFile(profile.photoPath);
    await _store.save(profile.copyWith(photoPath: ''));
    if (mounted) AppSnackbar.success(context, l10n.photoRemoved);
  }

  Future<void> _showAboutSheet() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String version = l10n.versionText(
      _packageInfo?.version ?? '1.0.0',
      _packageInfo?.buildNumber ?? '1',
    );
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        final ColorScheme colors = Theme.of(context).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.aboutTitle,
                  style: DesignTokens.screenTitle(colors.onSurface),
                ),
                const SizedBox(height: DesignTokens.space2),
                Text(
                  l10n.appTitle,
                  style: DesignTokens.rowTitle(colors.onSurface),
                ),
                const SizedBox(height: DesignTokens.space1),
                Text(
                  version,
                  style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                ),
                const SizedBox(height: DesignTokens.space1),
                Text(
                  l10n.aboutMessage,
                  style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l10n.logoutTitle),
            content: Text(l10n.logoutPlaceholder),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelButton),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.logoutRow),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    // TODO: real Google/Firebase sign-out arrives with login. No claim is made
    // that an account was signed out; this only clears the local session.
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: AppBottomBar.addRaise + DesignTokens.space3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              GroupEntrance(
                child: ValueListenableBuilder<ShopProfile>(
                  valueListenable: ShopProfileStore.notifier,
                  builder:
                      (
                        BuildContext context,
                        ShopProfile profile,
                        Widget? child,
                      ) {
                        return HeroHeader(
                          photo: _heroPhoto(profile),
                          title: profile.shopName.trim().isEmpty
                              ? l10n.yourShop
                              : profile.shopName.trim(),
                          subtitle: _heroSubtitle(profile),
                          onEditPhoto: () => _editPhoto(profile),
                          onTap: _openShopProfile,
                          busy: _photoBusy,
                        );
                      },
                ),
              ),
              GroupEntrance(
                child: SectionLabel(text: l10n.settingsShopSection),
              ),
              GroupEntrance(
                child: GroupedCard(
                  children: <Widget>[
                    SettingsRow(
                      icon: AppIcons.shop,
                      title: l10n.shopProfileTitle,
                      subtitle: l10n.shopProfileSubtitle,
                      onTap: _openShopProfile,
                    ),
                  ],
                ),
              ),
              GroupEntrance(
                child: SectionLabel(text: l10n.settingsPreferencesSection),
              ),
              GroupEntrance(
                child: GroupedCard(
                  children: <Widget>[
                    ValueListenableBuilder<Locale?>(
                      valueListenable: LocaleController.notifier,
                      builder:
                          (
                            BuildContext context,
                            Locale? locale,
                            Widget? child,
                          ) {
                            final int selected =
                                (locale ?? Localizations.localeOf(context))
                                        .languageCode ==
                                    'ur'
                                ? 1
                                : 0;
                            return SettingsRow(
                              icon: AppIcons.language,
                              title: l10n.languageLabel,
                              trailing: const SizedBox.shrink(),
                              below: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  AppSegmented(
                                    options: <String>[l10n.english, l10n.urdu],
                                    selectedIndex: selected,
                                    onChanged: (int index) =>
                                        LocaleController.set(
                                          index == 1
                                              ? const Locale('ur')
                                              : const Locale('en'),
                                        ),
                                  ),
                                  const SizedBox(height: DesignTokens.space1),
                                  Text(
                                    selected == 1
                                        ? l10n.urduPreview
                                        : l10n.englishPreview,
                                    style: DesignTokens.rowSubtitle(
                                      colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                    ),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: ThemeModeController.notifier,
                      builder:
                          (
                            BuildContext context,
                            ThemeMode mode,
                            Widget? child,
                          ) {
                            final int selected = switch (mode) {
                              ThemeMode.light => 1,
                              ThemeMode.dark => 2,
                              ThemeMode.system => 0,
                            };
                            return SettingsRow(
                              icon: AppIcons.theme,
                              title: l10n.themeLabel,
                              trailing: const SizedBox.shrink(),
                              below: AppSegmented(
                                options: <String>[
                                  l10n.themeSystem,
                                  l10n.themeLight,
                                  l10n.themeDark,
                                ],
                                selectedIndex: selected,
                                onChanged: (int index) {
                                  ThemeModeController.set(switch (index) {
                                    1 => ThemeMode.light,
                                    2 => ThemeMode.dark,
                                    _ => ThemeMode.system,
                                  });
                                },
                              ),
                            );
                          },
                    ),
                  ],
                ),
              ),
              GroupEntrance(
                child: SectionLabel(text: l10n.settingsDataSection),
              ),
              GroupEntrance(
                child: GroupedCard(
                  children: <Widget>[
                    SettingsRow(
                      icon: AppIcons.backup,
                      title: l10n.backupLabel,
                      subtitle: l10n.backupSubtitle,
                      enabled: false,
                      // TODO: enable once Google sign-in and cloud backup exist.
                      onTap: null,
                    ),
                  ],
                ),
              ),
              GroupEntrance(
                child: SectionLabel(text: l10n.settingsAboutSection),
              ),
              GroupEntrance(
                child: GroupedCard(
                  children: <Widget>[
                    SettingsRow(
                      icon: AppIcons.about,
                      title: l10n.aboutTitle,
                      subtitle: l10n.versionText(
                        _packageInfo?.version ?? '1.0.0',
                        _packageInfo?.buildNumber ?? '1',
                      ),
                      onTap: _showAboutSheet,
                    ),
                  ],
                ),
              ),
              GroupEntrance(
                child: SectionLabel(text: l10n.settingsAccountSection),
              ),
              GroupEntrance(
                child: GroupedCard(
                  children: <Widget>[
                    SettingsRow(
                      icon: AppIcons.logout,
                      title: l10n.logoutRow,
                      onTap: _confirmLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
