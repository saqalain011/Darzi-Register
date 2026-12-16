import 'package:flutter/foundation.dart';

/// Live state of the Google Drive backup shown in Settings.
enum BackupPhase { upToDate, backingUp, pending, failed }

/// Stable codes kept in [BackupStatus.reason] for the failures the UI knows.
///
/// Anything else in [BackupStatus.reason] is already short, readable text (for
/// example `HTTP 500: Internal error`) and is shown as-is.
class BackupFailureReason {
  const BackupFailureReason._();

  static const String driveNotEnabled = 'driveNotEnabled';
  static const String permissionNotGranted = 'permissionNotGranted';
  static const String noInternet = 'noInternet';
  static const String signInExpired = 'signInExpired';
}

@immutable
class BackupStatus {
  const BackupStatus({
    required this.phase,
    this.lastBackupTime,
    this.reason,
  });

  const BackupStatus.upToDate({this.lastBackupTime})
    : phase = BackupPhase.upToDate,
      reason = null;

  const BackupStatus.backingUp({this.lastBackupTime})
    : phase = BackupPhase.backingUp,
      reason = null;

  const BackupStatus.pending({this.lastBackupTime})
    : phase = BackupPhase.pending,
      reason = null;

  const BackupStatus.failed(this.reason, {this.lastBackupTime})
    : phase = BackupPhase.failed;

  final BackupPhase phase;
  final DateTime? lastBackupTime;
  final String? reason;

  bool get isBusy => phase == BackupPhase.backingUp;

  @override
  bool operator ==(Object other) =>
      other is BackupStatus &&
      other.phase == phase &&
      other.lastBackupTime == lastBackupTime &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(phase, lastBackupTime, reason);
}

/// Raised when a restore cannot proceed; the UI maps [reason] to ARB text.
enum RestoreFailure {
  noBackup,
  backupTooNew,
  invalidBackup,
  driveAccess,
  failed,
}

class RestoreException implements Exception {
  const RestoreException(this.reason, [this.cause]);

  final RestoreFailure reason;
  final Object? cause;

  @override
  String toString() => 'RestoreException($reason): $cause';
}
