import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/backup_service.dart';
import '../services/backup_state.dart';
import '../services/order_photo_service.dart';
import '../services/shop_profile.dart';
import '../services/startup_cache.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../utils/backup_text.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/loading_button.dart';
import 'main_shell.dart';
import 'shop_setup_screen.dart';

/// Google sign-in. Shown once per account and never again until log out.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;
  String? _busyMessage;

  Future<void> _signIn() async {
    if (_busy) return;
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final User user = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      final bool proceed = await _resolveAccount(user);
      if (!proceed || !mounted) return;

      final bool hasLocalData =
          await DatabaseHelper.instance.customerCount() > 0;
      bool restored = false;
      if (!hasLocalData) {
        final bool hasBackup = await BackupService.instance.hasBackup();
        if (!mounted) return;
        if (hasBackup) {
          final bool restore = await _askRestore();
          if (!mounted) return;
          if (restore) {
            setState(() => _busyMessage = l10n.restoring);
            await BackupService.instance.restore();
            restored = true;
            if (!mounted) return;
            AppSnackbar.success(context, l10n.restoreSuccess);
          }
        }
      }
      if (!mounted) return;
      // The background backup only starts once the account and restore choice
      // are settled, so nothing captures a half-erased or half-restored
      // database.
      await _startBackup(markPending: hasLocalData && !restored);
      if (!mounted) return;
      await _openNextScreen();
    } on AuthFailure catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, BackupText.authFailure(l10n, error.reason));
    } on RestoreException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        BackupText.restoreFailure(l10n, error.reason),
      );
      // The account is signed in and local data is untouched, so keep the
      // background backup alive even though the restore itself failed.
      await _startBackup(markPending: false);
      if (!mounted) return;
      await _openNextScreen();
    } on Object catch (error) {
      debugPrint('Google sign-in failed: $error');
      if (!mounted) return;
      AppSnackbar.error(context, l10n.signInFailed);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyMessage = null;
        });
      }
    }
  }

  /// Enforces one local owner. Two accounts are never merged.
  Future<bool> _resolveAccount(User user) async {
    final String? owner = await AuthService.instance.ownerUid();
    final bool hasLocalData = await DatabaseHelper.instance.customerCount() > 0;
    if (owner != null && owner != user.uid && hasLocalData) {
      if (!mounted) return false;
      final bool erase = await _askErase();
      if (!erase) {
        await AuthService.instance.signOut();
        return false;
      }
      // The explicit confirmation means the old account's local rows are
      // removed before the new account can use this phone.
      await DatabaseHelper.instance.deleteAllData();
      StartupCache.clear();
      await OrderPhotoService.instance.cleanupOrphanFolders(<int>{});
      await ShopProfileStore.instance.clear();
      await BackupService.instance.clearLocalBackupState();
    }
    await AuthService.instance.rememberOwner(user.uid);
    return true;
  }

  Future<bool> _askErase() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) => AlertDialog(
            title: Text(l10n.accountConflictTitle),
            content: Text(l10n.accountConflictMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancelButton),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.eraseLocalData),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _askRestore() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) => AlertDialog(
            title: Text(l10n.restorePromptTitle),
            content: Text(l10n.restorePromptMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.startFresh),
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

  /// Starts the Drive backup. [markPending] schedules a backup for data that
  /// existed before this version had a backup.
  Future<void> _startBackup({required bool markPending}) async {
    await BackupService.instance.start();
    if (markPending) BackupService.instance.notifyChange();
  }

  Future<void> _openNextScreen() async {
    final bool setupDone = await ShopProfileStore.instance.isSetupDone();
    if (!mounted) return;
    final Widget next = setupDone
        ? const MainShell()
        : const ShopSetupScreen();
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => next),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Image.asset(
                    DesignTokens.splashLogoAsset,
                    width: 96,
                    height: 96,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: DesignTokens.space3),
                  Text(
                    l10n.appTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space1),
                  Text(
                    l10n.splashTagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space4),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: LoadingButton(
                      label: l10n.continueWithGoogle,
                      icon: AppIcons.google,
                      isLoading: _busy,
                      onPressed: _signIn,
                    ),
                  ),
                  if (_busy && _busyMessage != null) ...<Widget>[
                    const SizedBox(height: DesignTokens.space2),
                    Text(
                      _busyMessage!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: DesignTokens.space2),
                  Text(
                    l10n.loginInternetNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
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
