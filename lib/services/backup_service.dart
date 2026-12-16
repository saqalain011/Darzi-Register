import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';
import '../models/order_photo.dart';
import 'auth_service.dart';
import 'backup_state.dart';
import 'order_photo_service.dart';
import 'shop_profile.dart';
import 'startup_cache.dart';

/// Minimal description of one file in the hidden Drive app data folder.
@immutable
class DriveFileInfo {
  const DriveFileInfo({required this.id, required this.name, this.modifiedTime});

  final String id;
  final String name;
  final DateTime? modifiedTime;
}

/// The small slice of Google Drive the backup needs. Keeping it abstract lets
/// widget tests run without network access.
abstract class DriveGateway {
  Future<List<DriveFileInfo>> listFiles();

  Future<Uint8List> download(String fileId);

  Future<String> upload(String name, Uint8List bytes, {String? fileId});

  Future<void> delete(String fileId);
}

/// Real Drive implementation backed by `googleapis` and a bearer token.
class GoogleDriveGateway implements DriveGateway {
  GoogleDriveGateway(String accessToken)
    : _api = drive.DriveApi(_BearerClient(http.Client(), accessToken));

  final drive.DriveApi _api;

  static const String appDataFolder = 'appDataFolder';

  @override
  Future<List<DriveFileInfo>> listFiles() async {
    final List<DriveFileInfo> files = <DriveFileInfo>[];
    String? pageToken;
    do {
      final drive.FileList result = await _api.files
          .list(
            spaces: appDataFolder,
            q: 'trashed = false',
            $fields: 'nextPageToken, files(id, name, modifiedTime)',
            pageSize: 1000,
            pageToken: pageToken,
          )
          .timeout(const Duration(seconds: 30));
      for (final drive.File file in result.files ?? <drive.File>[]) {
        final String? id = file.id;
        final String? name = file.name;
        if (id == null || name == null) continue;
        files.add(
          DriveFileInfo(
            id: id,
            name: name,
            modifiedTime: file.modifiedTime,
          ),
        );
      }
      pageToken = result.nextPageToken;
    } while (pageToken != null && pageToken.isNotEmpty);
    return files;
  }

  @override
  Future<Uint8List> download(String fileId) async {
    final drive.Media media =
        await _api.files
                .get(fileId, downloadOptions: drive.DownloadOptions.fullMedia)
                .timeout(const Duration(seconds: 60))
            as drive.Media;
    final BytesBuilder builder = BytesBuilder(copy: false);
    await for (final List<int> chunk in media.stream) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  @override
  Future<String> upload(
    String name,
    Uint8List bytes, {
    String? fileId,
  }) async {
    final drive.Media media = drive.Media(
      Stream<List<int>>.value(bytes),
      bytes.length,
      contentType: 'application/octet-stream',
    );
    if (fileId == null) {
      final drive.File created = await _api.files
          .create(
            drive.File(name: name, parents: <String>[appDataFolder]),
            uploadMedia: media,
            $fields: 'id',
          )
          .timeout(const Duration(seconds: 60));
      final String? id = created.id;
      if (id == null) throw StateError('Drive did not return a file id');
      return id;
    }
    final drive.File updated = await _api.files
        .update(drive.File(), fileId, uploadMedia: media, $fields: 'id')
        .timeout(const Duration(seconds: 60));
    return updated.id ?? fileId;
  }

  @override
  Future<void> delete(String fileId) =>
      _api.files.delete(fileId).timeout(const Duration(seconds: 30));
}

/// Adds the OAuth bearer token to every request made by `googleapis`.
class _BearerClient extends http.BaseClient {
  _BearerClient(this._inner, this._token);

  final http.Client _inner;
  final String _token;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}

/// Thrown internally when the phone has no usable connection.
class _Offline implements Exception {
  const _Offline();

  @override
  String toString() => 'No internet connection';
}

/// Google Drive backup of the local SQLite database and photos.
///
/// The local database is always the source of truth. This service only reacts
/// to local writes: it takes a consistent snapshot, zips it with a manifest and
/// uploads it to the user's hidden Drive app data folder. Nothing ever leaves
/// the phone except through this backup.
class BackupService {
  BackupService._();

  static final BackupService instance = BackupService._();

  /// Name of the zip in the app data folder.
  static const String databaseFileName = 'darzi_db.zip';

  /// Entries inside the zip.
  static const String manifestEntryName = 'manifest.json';
  static const String dbEntryName = 'darzi_register.db';

  /// Fixed name of the optional shop photo file.
  static const String shopPhotoFileName = 'shop_photo.jpg';

  /// Wait after the last local write before a backup starts.
  static const Duration debounce = Duration(seconds: 12);

  /// Never wait longer than this between retries.
  static const Duration maxBackoff = Duration(minutes: 15);

  static const String _pendingKey = 'backup.pending';
  static const String _lastTimeKey = 'backup.last_time';
  static const String _photoNamesKey = 'backup.photo_names';

  static final RegExp _orderPhotoPattern = RegExp(r'^order_(\d+)_(.+)\.jpg$');

  /// Live state for the Settings row.
  final ValueNotifier<BackupStatus> status = ValueNotifier<BackupStatus>(
    const BackupStatus.upToDate(),
  );

  /// Test seams. Production leaves these null.
  @visibleForTesting
  DriveGateway Function(String token)? gatewayFactory;
  @visibleForTesting
  Future<List<ConnectivityResult>> Function()? connectivityCheck;
  @visibleForTesting
  Stream<List<ConnectivityResult>>? connectivityStream;
  @visibleForTesting
  Future<Directory> Function()? documentsDirectory;
  @visibleForTesting
  Future<Directory> Function()? temporaryDirectory;

  SharedPreferences? _prefs;
  Timer? _debounceTimer;
  Timer? _retryTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  AppLifecycleListener? _lifecycleListener;

  bool _started = false;
  bool _running = false;
  bool _restoring = false;
  bool _rerun = false;
  bool _pending = false;
  int _generation = 0;
  int _failures = 0;
  DateTime? _lastBackupTime;

  bool get isStarted => _started;
  bool get isPending => _pending;

  /// Loads the persisted flags, starts the retry listeners and resumes any
  /// backup that did not finish. Safe to call more than once.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _prefs = await SharedPreferences.getInstance();
    _pending = _prefs?.getBool(_pendingKey) ?? false;
    _lastBackupTime = DateTime.tryParse(_prefs?.getString(_lastTimeKey) ?? '');

    status.value = _pending
        ? BackupStatus.pending(lastBackupTime: _lastBackupTime)
        : BackupStatus.upToDate(lastBackupTime: _lastBackupTime);

    _listenForConnectivity();
    try {
      _lifecycleListener = AppLifecycleListener(onResume: _onResume);
    } catch (error) {
      debugPrint('Could not listen for app resume: $error');
    }

    if (_pending && AuthService.instance.currentUser != null) {
      unawaited(_runBackup());
    }
  }

  /// Stops timers and listeners. Used when the account signs out and by tests.
  Future<void> stop() async {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    await _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
    _started = false;
    _running = false;
    _rerun = false;
    _pending = false;
    _failures = 0;
    status.value = BackupStatus.upToDate(lastBackupTime: _lastBackupTime);
  }

  /// Called by every successful local write. Never blocks the caller.
  void notifyChange() {
    if (!_started) return;
    if (AuthService.instance.currentUser == null) return;
    _generation++;
    final bool wasPending = _pending;
    _pending = true;
    if (!wasPending) unawaited(_persistPending());
    if (!_running) {
      status.value = BackupStatus.pending(lastBackupTime: _lastBackupTime);
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(_runBackup()));
  }

  /// Manual "Back up now". Returns true when the backup completed.
  Future<bool> backUpNow() async {
    await start();
    if (AuthService.instance.currentUser == null) return false;
    _generation++;
    _pending = true;
    await _persistPending();
    _failures = 0;
    _retryTimer?.cancel();
    await _runBackup(manual: true);
    return status.value.phase == BackupPhase.upToDate;
  }

  /// Forgets the local pending flag after a restore or account wipe.
  Future<void> resetAfterRestore({DateTime? lastBackupTime}) async {
    _prefs ??= await SharedPreferences.getInstance();
    _debounceTimer?.cancel();
    _retryTimer?.cancel();
    _pending = false;
    _rerun = false;
    _lastBackupTime = lastBackupTime ?? DateTime.now();
    await _persistState();
    status.value = BackupStatus.upToDate(lastBackupTime: _lastBackupTime);
  }

  /// True when a database zip exists in the Drive app data folder.
  ///
  /// Silent: returns false instead of prompting or throwing.
  Future<bool> hasBackup() async {
    try {
      final String? token = await AuthService.instance.driveAccessToken();
      if (token == null || token.isEmpty) return false;
      final DriveGateway gateway = _gateway(token);
      final List<DriveFileInfo> files = await gateway.listFiles();
      return files.any((DriveFileInfo file) => file.name == databaseFileName);
    } on Object catch (error, stack) {
      _logFailure(error, stack);
      return false;
    }
  }

  /// Best-effort removal of every file this app owns in the app data folder.
  Future<void> deleteRemoteBackup() async {
    try {
      final String? token = await AuthService.instance.driveAccessToken();
      if (token == null || token.isEmpty) return;
      final DriveGateway gateway = _gateway(token);
      final List<DriveFileInfo> files = await gateway.listFiles();
      for (final DriveFileInfo file in files) {
        try {
          await gateway.delete(file.id);
        } on Object catch (error, stack) {
          _logFailure(error, stack);
        }
      }
    } on Object catch (error, stack) {
      _logFailure(error, stack);
    }
  }

  /// Clears every persisted backup flag after the local data is erased for a
  /// new account. The next account starts with a clean backup state.
  Future<void> clearLocalBackupState() async {
    _prefs ??= await SharedPreferences.getInstance();
    _pending = false;
    _lastBackupTime = null;
    _generation = 0;
    _failures = 0;
    _debounceTimer?.cancel();
    _retryTimer?.cancel();
    await _prefs?.remove(_pendingKey);
    await _prefs?.remove(_lastTimeKey);
    await _prefs?.remove(_photoNamesKey);
    status.value = const BackupStatus.upToDate();
  }

  // ---------------------------------------------------------------------------
  // Upload
  // ---------------------------------------------------------------------------

  Future<void> _runBackup({bool manual = false}) async {
    if (!_started) return;
    if (_restoring) {
      // A restore owns the database file; the next write or resume backs up.
      _pending = true;
      return;
    }
    if (_running) {
      _rerun = true;
      return;
    }
    _running = true;
    _debounceTimer?.cancel();
    final int generationAtStart = _generation;
    status.value = BackupStatus.backingUp(lastBackupTime: _lastBackupTime);

    try {
      if (!await _isOnline()) throw const _Offline();
      final String? token = await AuthService.instance.driveAccessToken(
        prompt: manual,
      );
      _logDriveAccess(token);
      if (token == null || token.isEmpty) {
        throw const AuthFailure(AuthFailureReason.driveAccessDenied);
      }
      await _uploadAll(_gateway(token));

      _lastBackupTime = DateTime.now();
      _failures = 0;
      _pending = _generation != generationAtStart;
      await _persistState();
      status.value = _pending
          ? BackupStatus.pending(lastBackupTime: _lastBackupTime)
          : BackupStatus.upToDate(lastBackupTime: _lastBackupTime);
      if (_pending) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(debounce, () => unawaited(_runBackup()));
      }
    } on _Offline catch (error, stack) {
      _logFailure(error, stack);
      _pending = true;
      await _persistPending();
      status.value = BackupStatus.pending(lastBackupTime: _lastBackupTime);
      _scheduleRetry();
    } on Object catch (error, stack) {
      _pending = true;
      await _persistPending();
      status.value = BackupStatus.failed(
        _logFailure(error, stack),
        lastBackupTime: _lastBackupTime,
      );
      _scheduleRetry();
    } finally {
      _running = false;
    }

    if (_rerun) {
      _rerun = false;
      unawaited(_runBackup());
    }
  }

  Future<void> _uploadAll(DriveGateway gateway) async {
    final List<DriveFileInfo> remoteFiles = await gateway.listFiles();
    final Map<String, DriveFileInfo> byName = <String, DriveFileInfo>{
      for (final DriveFileInfo file in remoteFiles) file.name: file,
    };

    // 1. Consistent database snapshot, never a copy of the live file.
    final Directory temp = await _temporary();
    final File snapshot = File(
      p.join(temp.path, 'darzi_backup_${DateTime.now().microsecondsSinceEpoch}.db'),
    );
    try {
      await DatabaseHelper.instance.snapshotTo(snapshot);
      final Uint8List dbBytes = await snapshot.readAsBytes();
      final Archive archive = Archive();
      final Map<String, Object?> manifest = <String, Object?>{
        'appVersion': await _appVersion(),
        'dbVersion': DatabaseHelper.databaseVersion,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        // The shop profile is local-only, so it travels with the backup.
        'shop': ShopProfileStore.notifier.value.toBackupJson(),
      };
      final Uint8List manifestBytes = Uint8List.fromList(
        utf8.encode(jsonEncode(manifest)),
      );
      archive
        ..addFile(ArchiveFile(manifestEntryName, manifestBytes.length, manifestBytes))
        ..addFile(ArchiveFile(dbEntryName, dbBytes.length, dbBytes));
      final Uint8List zipBytes = ZipEncoder().encodeBytes(archive);

      final DriveFileInfo? existing = byName[databaseFileName];
      await gateway.upload(databaseFileName, zipBytes, fileId: existing?.id);
    } finally {
      // Ignore a missing temp file; the snapshot is never reused.
      try {
        if (await snapshot.exists()) await snapshot.delete();
      } on FileSystemException {
        // The temp directory is cleared by the OS.
      }
    }

    // 2. Order photos: immutable names, so only new ones are uploaded.
    final List<String> keep = <String>[];
    final List<OrderPhotoInfo> photos = await _localPhotos();
    for (final OrderPhotoInfo photo in photos) {
      final String name = 'order_${photo.orderId}_${photo.fileName}.jpg';
      keep.add(name);
      if (byName.containsKey(name)) continue;
      try {
        final Uint8List bytes = await photo.file.readAsBytes();
        await gateway.upload(name, bytes);
      } on Object catch (error, stack) {
        _logFailure(error, stack);
      }
    }
    final Set<String> keepSet = keep.toSet();
    for (final DriveFileInfo file in remoteFiles) {
      if (!file.name.startsWith('order_')) continue;
      if (keepSet.contains(file.name)) continue;
      try {
        await gateway.delete(file.id);
      } on Object catch (error, stack) {
        _logFailure(error, stack);
      }
    }

    // 3. The optional shop photo gets its own fixed-name file.
    final ShopProfile profile = ShopProfileStore.notifier.value;
    final File? shopPhoto = profile.photoPath.isEmpty
        ? null
        : File(profile.photoPath);
    if (shopPhoto != null && await shopPhoto.exists()) {
      final Uint8List bytes = await shopPhoto.readAsBytes();
      await gateway.upload(
        shopPhotoFileName,
        bytes,
        fileId: byName[shopPhotoFileName]?.id,
      );
      keep.add(shopPhotoFileName);
    } else if (byName.containsKey(shopPhotoFileName)) {
      await gateway.delete(byName[shopPhotoFileName]!.id);
    }

    await _prefs?.setStringList(_photoNamesKey, keep);
  }

  Future<List<OrderPhotoInfo>> _localPhotos() async {
    final List<OrderPhotoInfo> result = <OrderPhotoInfo>[];
    try {
      final List<OrderPhoto> photos = await DatabaseHelper.instance
          .getAllOrderPhotos();
      for (final OrderPhoto photo in photos) {
        final File file = await OrderPhotoService.instance.fileFor(
          photo.orderId,
          photo.fileName,
        );
        if (await file.exists()) {
          result.add(
            OrderPhotoInfo(
              orderId: photo.orderId,
              fileName: photo.fileName,
              file: file,
            ),
          );
        }
      }
    } on Object catch (error, stack) {
      _logFailure(error, stack);
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Restore
  // ---------------------------------------------------------------------------

  /// Downloads the latest zip, replaces the local database and restores photos.
  ///
  /// Throws [RestoreException] with a reason the UI can translate. The current
  /// database is copied to `<db path>.before_restore` before it is replaced.
  Future<void> restore({bool prompt = true}) async {
    // Block any pending/queued upload before it can overwrite the very backup
    // we are about to download with this device's (possibly empty) database.
    _restoring = true;
    try {
      await start();
      _debounceTimer?.cancel();
      _retryTimer?.cancel();
      await _waitForIdle();
      await _restore(prompt: prompt);
    } finally {
      _restoring = false;
    }
  }

  /// Waits (briefly) for an in-flight backup so the database file is free.
  Future<void> _waitForIdle() async {
    for (int attempt = 0; attempt < 120 && _running; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> _restore({bool prompt = true}) async {
    if (!await _isOnline()) {
      throw const RestoreException(RestoreFailure.driveAccess);
    }

    final String? token = await AuthService.instance.driveAccessToken(
      prompt: prompt,
    );
    if (token == null || token.isEmpty) {
      throw const RestoreException(RestoreFailure.driveAccess);
    }
    final DriveGateway gateway = _gateway(token);

    final List<DriveFileInfo> files;
    try {
      files = await gateway.listFiles();
    } on Object catch (error) {
      throw RestoreException(RestoreFailure.failed, error);
    }

    DriveFileInfo? zipInfo;
    for (final DriveFileInfo file in files) {
      if (file.name == databaseFileName) {
        zipInfo = file;
        break;
      }
    }
    if (zipInfo == null) throw const RestoreException(RestoreFailure.noBackup);

    final Uint8List zipBytes;
    try {
      zipBytes = await gateway.download(zipInfo.id);
    } on Object catch (error) {
      throw RestoreException(RestoreFailure.failed, error);
    }

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } on Object catch (error) {
      throw RestoreException(RestoreFailure.invalidBackup, error);
    }

    final ArchiveFile? manifestFile = archive.findFile(manifestEntryName);
    final ArchiveFile? dbFile = archive.findFile(dbEntryName);
    if (manifestFile == null || dbFile == null) {
      throw const RestoreException(RestoreFailure.invalidBackup);
    }

    Map<String, Object?> manifest;
    try {
      final Object? decoded = jsonDecode(
        utf8.decode(manifestFile.readBytes() ?? <int>[]),
      );
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('manifest is not an object');
      }
      manifest = decoded;
    } on Object catch (error) {
      throw RestoreException(RestoreFailure.invalidBackup, error);
    }

    final int backupDbVersion =
        (manifest['dbVersion'] as num?)?.toInt() ?? 0;
    if (backupDbVersion > DatabaseHelper.databaseVersion) {
      throw const RestoreException(RestoreFailure.backupTooNew);
    }

    final Uint8List? dbBytes = dbFile.readBytes();
    if (dbBytes == null || dbBytes.isEmpty) {
      throw const RestoreException(RestoreFailure.invalidBackup);
    }

    // Everything was verified; only now touch the local database.
    final String dbPath = await DatabaseHelper.instance.databaseFilePath();
    final File live = File(dbPath);
    try {
      if (await live.exists()) {
        await live.copy('$dbPath.before_restore');
      }
      await DatabaseHelper.instance.closeForRestore();
      await _deleteSidecarFiles(dbPath);
      await live.writeAsBytes(dbBytes, flush: true);
      // Opening runs any older-to-current migrations.
      await DatabaseHelper.instance.database;
    } on Object catch (error) {
      // Try to bring the previous database back if the swap failed halfway.
      try {
        final File safety = File('$dbPath.before_restore');
        if (!await live.exists() && await safety.exists()) {
          await safety.copy(dbPath);
        }
        await DatabaseHelper.instance.database;
      } on Object catch (restoreError) {
        debugPrint('Could not reopen the database: $restoreError');
      }
      throw RestoreException(RestoreFailure.failed, error);
    }

    // The shop identity travels in the manifest, so a restore on a new phone
    // keeps it. Backups made before this field existed simply skip this step.
    final Object? shopEntry = manifest['shop'];
    if (shopEntry is Map<String, Object?>) {
      final ShopProfile current = ShopProfileStore.notifier.value;
      await ShopProfileStore.instance.save(current.mergeBackupJson(shopEntry));
    }

    await _restorePhotos(gateway, files);
    await ShopProfileStore.instance.setSetupDone(true);
    // The startup rows belong to the replaced database.
    StartupCache.clear();

    await resetAfterRestore(lastBackupTime: DateTime.now());
  }

  Future<void> _restorePhotos(
    DriveGateway gateway,
    List<DriveFileInfo> files,
  ) async {
    final Directory documents = await _documents();
    final Directory root = Directory(
      p.join(documents.path, OrderPhotoService.rootFolder),
    );
    try {
      if (await root.exists()) await root.delete(recursive: true);
    } on FileSystemException {
      // Existing files are overwritten below.
    }

    for (final DriveFileInfo file in files) {
      final RegExpMatch? match = _orderPhotoPattern.firstMatch(file.name);
      if (match == null) continue;
      final int? orderId = int.tryParse(match.group(1) ?? '');
      final String? fileName = match.group(2);
      if (orderId == null || fileName == null) continue;
      try {
        final Uint8List bytes = await gateway.download(file.id);
        final Directory directory = Directory(
          p.join(root.path, '$orderId'),
        );
        await directory.create(recursive: true);
        await File(p.join(directory.path, fileName)).writeAsBytes(
          bytes,
          flush: true,
        );
      } on Object catch (error) {
        debugPrint('Could not restore ${file.name}: $error');
      }
    }

    DriveFileInfo? shopPhoto;
    for (final DriveFileInfo file in files) {
      if (file.name == shopPhotoFileName) {
        shopPhoto = file;
        break;
      }
    }
    if (shopPhoto == null) return;
    try {
      final Uint8List bytes = await gateway.download(shopPhoto.id);
      final String name =
          'shop_photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final String path = p.join(documents.path, name);
      await File(path).writeAsBytes(bytes, flush: true);
      final ShopProfile profile = ShopProfileStore.notifier.value;
      await ShopProfileStore.instance.save(profile.copyWith(photoPath: path));
    } on Object catch (error) {
      debugPrint('Could not restore the shop photo: $error');
    }
  }

  Future<void> _deleteSidecarFiles(String dbPath) async {
    for (final String suffix in <String>['-wal', '-shm', '-journal']) {
      try {
        final File file = File('$dbPath$suffix');
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // SQLite recreates them if needed.
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Retry plumbing
  // ---------------------------------------------------------------------------

  Future<bool> _isOnline() async {
    try {
      final List<ConnectivityResult> results =
          await (connectivityCheck ?? Connectivity().checkConnectivity)();
      if (results.isEmpty) return false;
      return results.any(
        (ConnectivityResult result) => result != ConnectivityResult.none,
      );
    } on Object catch (error) {
      // If the platform cannot answer, let the network call decide.
      debugPrint('Connectivity check failed: $error');
      return true;
    }
  }

  void _listenForConnectivity() {
    try {
      final Stream<List<ConnectivityResult>> stream =
          connectivityStream ?? Connectivity().onConnectivityChanged;
      _connectivitySubscription = stream.listen(
        (List<ConnectivityResult> results) {
          final bool online = results.isNotEmpty &&
              results.any(
                (ConnectivityResult result) =>
                    result != ConnectivityResult.none,
              );
          if (!online || !_pending || _running) return;
          _retryTimer?.cancel();
          _failures = 0;
          unawaited(_runBackup());
        },
        onError: (Object error) {
          debugPrint('Connectivity stream failed: $error');
        },
      );
    } on Object catch (error) {
      debugPrint('Could not listen for connectivity: $error');
    }
  }

  void _onResume() {
    if (!_pending || _running) return;
    _retryTimer?.cancel();
    unawaited(_runBackup());
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _failures++;
    final int seconds = math.min(1 << math.min(_failures, 10), 900);
    _retryTimer = Timer(Duration(seconds: seconds), () {
      if (_pending && !_running) unawaited(_runBackup());
    });
  }

  /// Logs whether the signed-in account really granted the Drive app data
  /// scope, together with the Google account the token belongs to.
  void _logDriveAccess(String? token) {
    final bool granted = token != null && token.isNotEmpty;
    debugPrint(
      'BACKUP: ${AuthService.driveAppDataScope} granted=$granted '
      'account=${AuthService.instance.email}',
    );
  }

  /// Prints the full failure details and returns the short reason for Settings.
  ///
  /// Every line starts with `BACKUP ERROR:` so failures stand out in the log.
  String _logFailure(Object error, [StackTrace? stack]) {
    final StringBuffer details = StringBuffer(
      'BACKUP ERROR: ${error.runtimeType}: $error',
    );
    if (error is drive.DetailedApiRequestError) {
      final List<String> reasons = <String>[];
      for (final detail in error.errors) {
        final String? reason = detail.reason;
        if (reason != null && reason.isNotEmpty) reasons.add(reason);
      }
      details
        ..write(' | HTTP ${error.status ?? '?'}')
        ..write(' | reason=${reasons.join(',')}')
        ..write(' | message=${error.message ?? ''}');
      final Map<String, dynamic>? body = error.jsonResponse;
      if (body != null) details.write(' | body=${jsonEncode(body)}');
    } else if (error is AuthFailure) {
      details.write(' | authReason=${error.reason.name}');
      final Object? cause = error.cause;
      if (cause != null) {
        details.write(' | cause=${cause.runtimeType}: $cause');
      }
    }
    debugPrint(details.toString());
    if (stack != null) debugPrint('BACKUP ERROR: stack: $stack');
    return _reasonFor(error);
  }

  /// Maps a failure to the short reason shown under "Failed" in Settings.
  String _reasonFor(Object error) {
    if (error is _Offline) return BackupFailureReason.noInternet;
    if (error is AuthFailure) {
      switch (error.reason) {
        case AuthFailureReason.driveAccessDenied:
        case AuthFailureReason.cancelled:
          return BackupFailureReason.permissionNotGranted;
        case AuthFailureReason.noInternet:
          return BackupFailureReason.noInternet;
        case AuthFailureReason.requiresRecentLogin:
        case AuthFailureReason.signInNotEnabled:
        case AuthFailureReason.configMissing:
        case AuthFailureReason.unknown:
          return BackupFailureReason.signInExpired;
      }
    }
    if (error is drive.DetailedApiRequestError) {
      final String text = _apiErrorText(error);
      if (error.status == 403 &&
          (text.contains('accessnotconfigured') ||
              text.contains('drive api has not been used'))) {
        return BackupFailureReason.driveNotEnabled;
      }
      if (error.status == 401) return BackupFailureReason.permissionNotGranted;
      return 'HTTP ${error.status ?? '?'}: ${_shortMessage(error.message)}';
    }
    if (_isNetworkError(error)) return BackupFailureReason.noInternet;
    return _shortMessage(error.toString());
  }

  /// The message, error reasons and body of a Google API error, lower-cased.
  String _apiErrorText(drive.DetailedApiRequestError error) {
    final StringBuffer text = StringBuffer(error.message ?? '');
    for (final detail in error.errors) {
      text
        ..write(' ')
        ..write(detail.reason ?? '')
        ..write(' ')
        ..write(detail.message ?? '');
    }
    final Map<String, dynamic>? body = error.jsonResponse;
    if (body != null) {
      text
        ..write(' ')
        ..write(jsonEncode(body));
    }
    return text.toString().toLowerCase();
  }

  bool _isNetworkError(Object error) {
    if (error is SocketException ||
        error is http.ClientException ||
        error is TimeoutException ||
        error is HandshakeException) {
      return true;
    }
    final String text = error.toString().toLowerCase();
    return text.contains('network') ||
        text.contains('socket') ||
        text.contains('connection') ||
        text.contains('failed host lookup') ||
        text.contains('timed out');
  }

  /// One trimmed, whitespace-normalized line, capped for the Settings row.
  String _shortMessage(String? raw) {
    final String text = (raw ?? 'Unknown error')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty) return 'Unknown error';
    return text.length <= 140 ? text : '${text.substring(0, 137)}...';
  }

  // ---------------------------------------------------------------------------
  // Persistence and helpers
  // ---------------------------------------------------------------------------

  Future<void> _persistPending() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs?.setBool(_pendingKey, _pending);
  }

  Future<void> _persistState() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs?.setBool(_pendingKey, _pending);
    final DateTime? time = _lastBackupTime;
    if (time != null) {
      await _prefs?.setString(_lastTimeKey, time.toIso8601String());
    }
  }

  DriveGateway _gateway(String token) =>
      (gatewayFactory ?? GoogleDriveGateway.new)(token);

  Future<Directory> _documents() async =>
      (documentsDirectory ?? getApplicationDocumentsDirectory)();

  Future<Directory> _temporary() async =>
      (temporaryDirectory ?? getTemporaryDirectory)();

  Future<String> _appVersion() async {
    try {
      final PackageInfo info = await PackageInfo.fromPlatform();
      return info.version;
    } on Object {
      return '1.0.0';
    }
  }
}

/// One locally stored order photo resolved to its file.
@immutable
class OrderPhotoInfo {
  const OrderPhotoInfo({
    required this.orderId,
    required this.fileName,
    required this.file,
  });

  final int orderId;
  final String fileName;
  final File file;
}
