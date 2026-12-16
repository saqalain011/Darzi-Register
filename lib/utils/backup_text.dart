import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/backup_state.dart';

/// Maps auth/backup failure reasons to the strings the user sees.
class BackupText {
  const BackupText._();

  static String authFailure(AppLocalizations l10n, AuthFailureReason reason) {
    return switch (reason) {
      AuthFailureReason.cancelled => l10n.signInCancelled,
      AuthFailureReason.noInternet => l10n.signInNoInternet,
      AuthFailureReason.signInNotEnabled => l10n.signInNotEnabled,
      AuthFailureReason.configMissing => l10n.signInConfigMissing,
      AuthFailureReason.requiresRecentLogin => l10n.signInRecentLogin,
      AuthFailureReason.driveAccessDenied => l10n.driveAccessDenied,
      AuthFailureReason.unknown => l10n.signInFailed,
    };
  }

  static String restoreFailure(AppLocalizations l10n, RestoreFailure reason) {
    return switch (reason) {
      RestoreFailure.noBackup => l10n.restoreNoBackup,
      RestoreFailure.backupTooNew => l10n.restoreTooNew,
      RestoreFailure.invalidBackup => l10n.restoreInvalid,
      RestoreFailure.driveAccess => l10n.restoreDriveAccess,
      RestoreFailure.failed => l10n.restoreFailed,
    };
  }

  /// Short reason shown under "Failed, tap to retry" in the Backup row.
  ///
  /// Unknown reasons are already readable text, such as `HTTP 500: ...`.
  static String backupFailure(AppLocalizations l10n, String? reason) {
    if (reason == null) return l10n.backupTapToRetry;
    return switch (reason) {
      BackupFailureReason.driveNotEnabled => l10n.backupFailureDriveNotEnabled,
      BackupFailureReason.permissionNotGranted => l10n.backupFailurePermission,
      BackupFailureReason.noInternet => l10n.backupFailureNoInternet,
      BackupFailureReason.signInExpired => l10n.backupFailureSignInExpired,
      _ => reason,
    };
  }
}
