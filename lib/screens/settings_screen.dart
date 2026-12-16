import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features/customers/customers_logic.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/backup_service.dart';
import '../services/backup_state.dart';
import '../services/locale_store.dart';
import '../services/shop_photo.dart';
import '../services/shop_profile.dart';
import '../services/theme_mode_store.dart';
import '../utils/backup_text.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_spacing.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../ui/design/grouped_card.dart';
import '../ui/design/section_label.dart';
import '../ui/design/settings_row.dart';
import '../ui/design/shop_photo_sheet.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'shop_profile_screen.dart';

/// The prefilled WhatsApp link used by the Contact support row.
Uri buildSupportUri(String message) => Uri.parse(
  'https://wa.me/${DesignTokens.supportNumber}?text=${Uri.encodeComponent(message)}',
);

/// Premium Settings tab: compact shop card, grouped sections and account.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => SettingsScreenState();
}

/// Public so the shell can scroll the Settings list back to the top.
class SettingsScreenState extends State<SettingsScreen> {
  final ScrollController _scrollController = ScrollController();
  static const ShopProfileStore _store = ShopProfileStore();

  PackageInfo? _packageInfo;
  bool _photoBusy = false;
  bool _backupBusy = false;
  bool _restoring = false;

  void scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _store.load();
    _loadPackageInfo();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final PackageInfo info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _packageInfo = info);
    } catch (error) {
      debugPrint('Failed to read package info: $error');
    }
  }

  String get _version =>
      '${_packageInfo?.version ?? '1.0.0'} (${_packageInfo?.buildNumber ?? '1'})';

  /// Muted, single-line end value used by every settings row.
  Widget _value(BuildContext context, String text) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120),
      child: Text(
        text,
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
      ),
    );
  }

  ImageProvider? _photo(ShopProfile profile) {
    if (profile.photoPath.isEmpty) return null;
    final File file = File(profile.photoPath);
    return file.existsSync() ? FileImage(file) : null;
  }

  TimeOfDay _parseTime(String value, TimeOfDay fallback) {
    final List<String> parts = value.split(':');
    if (parts.length != 2) return fallback;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return fallback;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(BuildContext context, String value, TimeOfDay fallback) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        _parseTime(value, fallback),
        alwaysUse24HourFormat: false,
      );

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

  Future<void> _chooseTime(ShopProfile profile, {required bool opening}) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    fallback(String value) => _parseTime(
      value,
      opening
          ? const TimeOfDay(hour: 9, minute: 0)
          : const TimeOfDay(hour: 20, minute: 0),
    );
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: fallback(
        opening ? profile.openingTime : profile.closingTime,
      ),
    );
    if (picked == null) return;
    final String value =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}';
    await _store.save(
      opening
          ? profile.copyWith(openingTime: value)
          : profile.copyWith(closingTime: value),
    );
    if (mounted) AppSnackbar.success(context, l10n.saved);
  }

  Future<void> _showTimingSheet(ShopProfile profile) async {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TimeOfDay open = const TimeOfDay(hour: 9, minute: 0);
    final TimeOfDay close = const TimeOfDay(hour: 20, minute: 0);
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.space1,
                  ),
                  child: Text(
                    l10n.shopTiming,
                    style: DesignTokens.sectionLabel(colors.onSurfaceVariant),
                  ),
                ),
                GroupedCard(
                  children: <Widget>[
                    SettingsRow(
                      icon: AppIcons.clock,
                      title: l10n.openingTime,
                      minHeight: DesignTokens.rowMinHeight,
                      trailing: _value(
                        context,
                        _formatTime(context, profile.openingTime, open),
                      ),
                      showChevron: false,
                      onTap: () {
                        Navigator.of(context).pop();
                        _chooseTime(profile, opening: true);
                      },
                    ),
                    SettingsRow(
                      icon: AppIcons.clock,
                      title: l10n.closingTime,
                      minHeight: DesignTokens.rowMinHeight,
                      trailing: _value(
                        context,
                        _formatTime(context, profile.closingTime, close),
                      ),
                      showChevron: false,
                      onTap: () {
                        Navigator.of(context).pop();
                        _chooseTime(profile, opening: false);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showChoiceSheet({
    required String title,
    required IconData leadingIcon,
    required List<String> labels,
    required int selected,
    required ValueChanged<int> onSelected,
  }) async {
    // The sheet is dismissed before the choice is applied, so its exit
    // animation never overlaps the theme/locale rebuild.
    final int? chosen = await showModalBottomSheet<int>(
      context: context,
      builder: (BuildContext context) {
        final ColorScheme colors = Theme.of(context).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.space1,
                  ),
                  child: Text(
                    title,
                    style: DesignTokens.sectionLabel(colors.onSurfaceVariant),
                  ),
                ),
                GroupedCard(
                  children: <Widget>[
                    for (int index = 0; index < labels.length; index++)
                      SettingsRow(
                        icon: leadingIcon,
                        title: labels[index],
                        minHeight: DesignTokens.rowMinHeight,
                        trailing: index == selected
                            ? Icon(
                                AppIcons.check,
                                size: DesignTokens.iconSize,
                                color: colors.primary,
                              )
                            : const SizedBox.shrink(),
                        showChevron: false,
                        onTap: () => Navigator.of(context).pop(index),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (chosen != null) onSelected(chosen);
  }

  Future<void> _contactSupport(ShopProfile profile) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uri uri = buildSupportUri(
      l10n.supportMessage(_version, profile.shopName.trim()),
    );
    try {
      final bool opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('No app found for $uri');
    } catch (error) {
      debugPrint('Failed to launch $uri: $error');
      if (mounted) AppSnackbar.error(context, l10n.launchFailed);
    }
  }

  String _relativeTime(AppLocalizations l10n, DateTime time) {
    final Duration diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
    return l10n.timeDaysAgo(diff.inDays);
  }

  (String, Color, String, String?) _backupInfo(
    AppLocalizations l10n,
    BackupStatus status,
  ) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    switch (status.phase) {
      case BackupPhase.upToDate:
        final DateTime? time = status.lastBackupTime;
        if (time == null) {
          return (l10n.notSetUp, colors.onSurfaceVariant, l10n.never, null);
        }
        return (
          l10n.backupUpToDate,
          DesignTokens.positive(context),
          l10n.backupLastBackup(_relativeTime(l10n, time)),
          null,
        );
      case BackupPhase.backingUp:
        final DateTime? time = status.lastBackupTime;
        return (
          l10n.backupInProgress,
          colors.primary,
          time == null
              ? l10n.backupFirstRun
              : l10n.backupLastBackup(_relativeTime(l10n, time)),
          null,
        );
      case BackupPhase.pending:
        return (
          l10n.backupPending,
          DesignTokens.warning(context),
          l10n.backupWaitingForInternet,
          null,
        );
      case BackupPhase.failed:
        final String? reason = status.reason;
        return (
          l10n.backupFailed,
          colors.error,
          l10n.backupTapToRetry,
          reason == null ? null : BackupText.backupFailure(l10n, reason),
        );
    }
  }

  Future<void> _backUpNow() async {
    if (_backupBusy || _restoring) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _backupBusy = true);
    try {
      final bool ok = await BackupService.instance.backUpNow();
      if (!mounted) return;
      if (ok) {
        AppSnackbar.success(context, l10n.backupManualSuccess);
      } else {
        AppSnackbar.error(context, l10n.backupManualFailed);
      }
    } catch (error) {
      debugPrint('Manual backup failed: $error');
      if (mounted) AppSnackbar.error(context, l10n.backupManualFailed);
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<bool> _confirmRestore() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: Text(l10n.restoreConfirmTitle),
            content: Text(l10n.restoreConfirmMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.restoreNow),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _restoreFromDrive() async {
    if (_restoring || _backupBusy) return;
    if (!await _confirmRestore() || !mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _restoring = true);
    try {
      await BackupService.instance.restore();
      if (!mounted) return;
      AppSnackbar.success(context, l10n.restoreSuccess);
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
        (Route<dynamic> route) => false,
      );
    } on RestoreException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        BackupText.restoreFailure(l10n, error.reason),
      );
    } catch (error) {
      debugPrint('Restore failed: $error');
      if (mounted) AppSnackbar.error(context, l10n.restoreFailed);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _confirmLogout() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BackupPhase phase = BackupService.instance.status.value.phase;
    final bool backupPending =
        phase == BackupPhase.pending || phase == BackupPhase.failed;
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              backupPending ? l10n.logoutPendingBackupTitle : l10n.logoutTitle,
            ),
            content: Text(
              backupPending
                  ? l10n.logoutPendingBackupMessage
                  : l10n.logoutMessage,
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  backupPending ? l10n.logoutAnyway : l10n.logoutRow,
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    // Local data is kept; only the Google/Firebase session ends.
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
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.only(bottom: DesignTokens.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Same header style and margins as Home, Customers and Orders.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.stepHeaderHorizontalPadding,
                  vertical: DesignTokens.space2,
                ),
                child: Text(
                  l10n.settingsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DesignTokens.screenTitle(colors.onSurface),
                ),
              ),
              ValueListenableBuilder<ShopProfile>(
                valueListenable: ShopProfileStore.notifier,
                builder: (BuildContext context, ShopProfile profile, Widget? child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _ShopSummaryCard(
                        profile: profile,
                        photo: _photo(profile),
                        busy: _photoBusy,
                        onTap: _openShopProfile,
                        onEditPhoto: () => _editPhoto(profile),
                      ),
                      SectionLabel(text: l10n.settingsShopSection),
                      GroupedCard(
                        children: <Widget>[
                          SettingsRow(
                            icon: AppIcons.shop,
                            title: l10n.shopProfileTitle,
                            minHeight: DesignTokens.rowMinHeight,
                            onTap: _openShopProfile,
                          ),
                          SettingsRow(
                            icon: AppIcons.clock,
                            title: l10n.shopTiming,
                            minHeight: DesignTokens.rowMinHeight,
                            trailing: _value(
                              context,
                              '${_formatTime(context, profile.openingTime, const TimeOfDay(hour: 9, minute: 0))} - '
                              '${_formatTime(context, profile.closingTime, const TimeOfDay(hour: 20, minute: 0))}',
                            ),
                            onTap: () => _showTimingSheet(profile),
                          ),
                        ],
                      ),
                      SectionLabel(text: l10n.settingsPreferencesSection),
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
                              return GroupedCard(
                                children: <Widget>[
                                  SettingsRow(
                                    icon: AppIcons.language,
                                    title: l10n.languageLabel,
                                    minHeight: DesignTokens.rowMinHeight,
                                    trailing: _value(
                                      context,
                                      selected == 1 ? l10n.urdu : l10n.english,
                                    ),
                                    onTap: () => _showChoiceSheet(
                                      title: l10n.languageLabel,
                                      leadingIcon: AppIcons.language,
                                      labels: <String>[l10n.english, l10n.urdu],
                                      selected: selected,
                                      onSelected: (int index) =>
                                          LocaleController.set(
                                            index == 1
                                                ? const Locale('ur')
                                                : const Locale('en'),
                                          ),
                                    ),
                                  ),
                                ],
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
                              return GroupedCard(
                                children: <Widget>[
                                  SettingsRow(
                                    icon: AppIcons.theme,
                                    title: l10n.themeLabel,
                                    minHeight: DesignTokens.rowMinHeight,
                                    trailing: _value(
                                      context,
                                      <String>[
                                        l10n.themeSystem,
                                        l10n.themeLight,
                                        l10n.themeDark,
                                      ][selected],
                                    ),
                                    onTap: () => _showChoiceSheet(
                                      title: l10n.themeLabel,
                                      leadingIcon: AppIcons.theme,
                                      labels: <String>[
                                        l10n.themeSystem,
                                        l10n.themeLight,
                                        l10n.themeDark,
                                      ],
                                      selected: selected,
                                      onSelected: (int index) =>
                                          ThemeModeController.set(
                                            switch (index) {
                                              1 => ThemeMode.light,
                                              2 => ThemeMode.dark,
                                              _ => ThemeMode.system,
                                            },
                                          ),
                                    ),
                                  ),
                                ],
                              );
                            },
                      ),
                      SectionLabel(text: l10n.settingsDataSection),
                      ValueListenableBuilder<BackupStatus>(
                        valueListenable: BackupService.instance.status,
                        builder:
                            (
                              BuildContext context,
                              BackupStatus status,
                              Widget? child,
                            ) {
                              final (
                                String label,
                                Color color,
                                String detail,
                                String? failure,
                              ) = _backupInfo(l10n, status);
                              final bool busy =
                                  status.phase == BackupPhase.backingUp ||
                                  _backupBusy ||
                                  _restoring;
                              return GroupedCard(
                                children: <Widget>[
                                  SettingsRow(
                                    icon: AppIcons.backup,
                                    title: l10n.backupLabel,
                                    subtitle: detail,
                                    below: failure == null
                                        ? null
                                        : Text(
                                            failure,
                                            style: DesignTokens.caption(
                                              colors.error,
                                            ),
                                          ),
                                    minHeight: DesignTokens.rowMinHeight,
                                    onTap: busy ? null : _backUpNow,
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        if (status.phase ==
                                            BackupPhase.backingUp) ...<Widget>[
                                          SizedBox(
                                            width: 13,
                                            height: 13,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: color,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Flexible(
                                          child: Text(
                                            label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DesignTokens.rowSubtitle(
                                              color,
                                            ).copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SettingsRow(
                                    icon: AppIcons.google,
                                    title: l10n.googleAccountLabel,
                                    minHeight: DesignTokens.rowMinHeight,
                                    trailing: _value(
                                      context,
                                      AuthService.instance.email.isEmpty
                                          ? l10n.notConnected
                                          : AuthService.instance.email,
                                    ),
                                    showChevron: false,
                                  ),
                                  SettingsRow(
                                    icon: AppIcons.upload,
                                    title: l10n.backUpNow,
                                    minHeight: DesignTokens.rowMinHeight,
                                    trailing: _backupBusy
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : null,
                                    showChevron: false,
                                    onTap: busy ? null : _backUpNow,
                                  ),
                                  SettingsRow(
                                    icon: AppIcons.restore,
                                    title: l10n.restoreFromDrive,
                                    minHeight: DesignTokens.rowMinHeight,
                                    trailing: _restoring
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : null,
                                    onTap: busy ? null : _restoreFromDrive,
                                  ),
                                ],
                              );
                            },
                      ),
                      SectionLabel(text: l10n.settingsAboutSection),
                      GroupedCard(
                        children: <Widget>[
                          SettingsRow(
                            icon: AppIcons.about,
                            title: l10n.appVersion,
                            minHeight: DesignTokens.rowMinHeight,
                            trailing: _value(context, _version),
                            showChevron: false,
                          ),
                          SettingsRow(
                            icon: AppIcons.whatsapp,
                            title: l10n.contactSupport,
                            minHeight: DesignTokens.rowMinHeight,
                            trailing: Icon(
                              AppIcons.whatsapp,
                              size: DesignTokens.chevronSize,
                              color: colors.primary,
                            ),
                            showChevron: false,
                            onTap: () => _contactSupport(profile),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.space2),
                      AppCard(
                        verticalMargin: 4,
                        child: SettingsRow(
                          icon: AppIcons.logout,
                          title: l10n.logoutRow,
                          danger: true,
                          minHeight: DesignTokens.rowMinHeight,
                          trailing: const SizedBox.shrink(),
                          showChevron: false,
                          onTap: _confirmLogout,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact shop identity card with a camera-badged round photo.
class _ShopSummaryCard extends StatelessWidget {
  const _ShopSummaryCard({
    required this.profile,
    required this.photo,
    required this.busy,
    required this.onTap,
    required this.onEditPhoto,
  });

  final ShopProfile profile;
  final ImageProvider? photo;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onEditPhoto;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = profile.shopName.trim().isEmpty
        ? l10n.yourShop
        : profile.shopName.trim();

    return AppCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        onTap: onTap,
        child: Row(
          children: <Widget>[
            GestureDetector(
              onTap: busy ? null : onEditPhoto,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: DesignTokens.tint(context),
                      image: photo == null
                          ? null
                          : DecorationImage(image: photo!, fit: BoxFit.cover),
                    ),
                    child: photo == null
                        ? Center(
                            child: Text(
                              initialsOf(name),
                              style: DesignTokens.rowTitle(colors.onSurface),
                            ),
                          )
                        : null,
                  ),
                  Positioned.directional(
                    textDirection: Directionality.of(context),
                    end: -2,
                    bottom: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primary,
                        border: Border.all(color: colors.surface, width: 2),
                      ),
                      child: Icon(
                        AppIcons.camera,
                        size: 11,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: DesignTokens.space2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DesignTokens.rowTitle(colors.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile.mobile.isEmpty
                        ? l10n.noPhone
                        : formatPhone(profile.mobile),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: onTap,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.edit),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
