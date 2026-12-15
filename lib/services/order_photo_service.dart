import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/database_helper.dart';
import '../models/order_photo.dart';

/// The camera/gallery permission was denied by the user or the platform.
class OrderPhotoDenied implements Exception {
  const OrderPhotoDenied();
}

/// The user closed the picker without choosing an image.
class OrderPhotoCancelled implements Exception {
  const OrderPhotoCancelled();
}

/// The order already holds [OrderPhotoService.maxPhotos] photos.
class OrderPhotoLimitReached implements Exception {
  const OrderPhotoLimitReached();
}

/// The photo could not be read, compressed or written.
class OrderPhotoFailed implements Exception {
  const OrderPhotoFailed(this.cause);

  final Object cause;

  @override
  String toString() => 'OrderPhotoFailed: $cause';
}

/// Abstraction so widget tests can supply a fake picker.
abstract class OrderPhotoPicker {
  const OrderPhotoPicker();

  Future<XFile?> pick(ImageSource source);
}

class DefaultOrderPhotoPicker extends OrderPhotoPicker {
  DefaultOrderPhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<XFile?> pick(ImageSource source) =>
      _picker.pickImage(source: source);
}

/// Abstraction so widget tests can verify compression was requested.
abstract class OrderPhotoCompressor {
  const OrderPhotoCompressor();

  Future<XFile?> compress(
    String sourcePath,
    String targetPath, {
    required int quality,
    required int maxSide,
  });
}

class DefaultOrderPhotoCompressor extends OrderPhotoCompressor {
  const DefaultOrderPhotoCompressor();

  @override
  Future<XFile?> compress(
    String sourcePath,
    String targetPath, {
    required int quality,
    required int maxSide,
  }) {
    return FlutterImageCompress.compressAndGetFile(
      sourcePath,
      targetPath,
      quality: quality,
      minWidth: maxSide,
      minHeight: maxSide,
      format: CompressFormat.jpeg,
    );
  }
}

/// Picks, compresses and stores cloth photos for orders.
///
/// Files live under `<app documents>/order_photos/<orderId>/<timestamp>.jpg`.
/// Only the file name is stored in SQLite, so a later restore on another phone
/// keeps working.
class OrderPhotoService {
  OrderPhotoService({
    OrderPhotoPicker? picker,
    OrderPhotoCompressor? compressor,
    Future<Directory> Function()? documentsDirectory,
    Future<Directory> Function()? temporaryDirectory,
  }) : picker = picker ?? DefaultOrderPhotoPicker(),
       compressor = compressor ?? const DefaultOrderPhotoCompressor(),
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  /// Shared instance used by the wizard and the order screens.
  static final OrderPhotoService instance = OrderPhotoService();

  /// Hard limit per order, also enforced by the repository.
  static const int maxPhotos = 3;

  /// Longest side of the stored JPEG.
  static const int maxSide = 1280;

  /// Upper bound for one stored photo.
  static const int targetBytes = 200 * 1024;

  /// JPEG qualities tried until the file fits [targetBytes].
  static const List<int> qualities = <int>[80, 70, 60, 50, 40];

  /// Root folder name under the documents directory.
  static const String rootFolder = 'order_photos';

  /// Folder that holds not-yet-saved wizard photos (inside the cache dir).
  static const String tempFolder = 'order_photos_tmp';

  /// Temp photos older than this are removed at start-up.
  static const Duration tempMaxAge = Duration(days: 1);

  final OrderPhotoPicker picker;
  final OrderPhotoCompressor compressor;
  final Future<Directory> Function() _documentsDirectory;
  final Future<Directory> Function() _temporaryDirectory;

  /// Folder that stores the photos of [orderId].
  Future<Directory> orderDirectory(int orderId) async {
    final Directory documents = await _documentsDirectory();
    return Directory(p.join(documents.path, rootFolder, '$orderId'));
  }

  /// Absolute file for one stored photo.
  Future<File> fileFor(int orderId, String fileName) async {
    final Directory directory = await orderDirectory(orderId);
    return File(p.join(directory.path, fileName));
  }

  /// Camera/gallery pick that returns a compressed temp file.
  ///
  /// The wizard keeps these paths and moves them into the order folder inside
  /// the save transaction. Discarding the wizard deletes them.
  Future<String> pickTempPhoto(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await picker.pick(source);
    } on Object catch (error) {
      final String message = error.toString().toLowerCase();
      if (message.contains('denied') ||
          message.contains('permission') ||
          message.contains('camera_access')) {
        throw const OrderPhotoDenied();
      }
      throw OrderPhotoFailed(error);
    }
    if (picked == null) throw const OrderPhotoCancelled();

    final Directory temp = await _tempDirectory();
    final String targetPath = p.join(
      temp.path,
      '${DateTime.now().microsecondsSinceEpoch}_${p.basename(picked.path)}',
    );

    try {
      final String? compressed = await _compress(picked.path, targetPath);
      if (compressed == null) throw const OrderPhotoFailed('compression');
      return compressed;
    } on OrderPhotoFailed {
      rethrow;
    } on Object catch (error) {
      throw OrderPhotoFailed(error);
    }
  }

  /// Compresses [sourcePath] into [targetPath], lowering quality until the
  /// file fits. Returns the written path.
  Future<String?> _compress(String sourcePath, String targetPath) async {
    String path = targetPath;
    for (final int quality in qualities) {
      final XFile? result = await compressor.compress(
        sourcePath,
        path,
        quality: quality,
        maxSide: maxSide,
      );
      if (result == null) return null;
      path = result.path;
      try {
        if (File(path).lengthSync() <= targetBytes) break;
      } on FileSystemException {
        return null;
      }
    }
    return path;
  }

  /// Moves [tempPaths] into the order folder and returns the stored names.
  ///
  /// Call this inside the database transaction so a failure leaves no rows.
  /// Already moved files are removed again when a later move fails.
  Future<List<String>> moveTempIntoOrder(
    int orderId,
    List<String> tempPaths,
  ) async {
    if (tempPaths.length > maxPhotos) throw const OrderPhotoLimitReached();
    final Directory directory = await orderDirectory(orderId);
    await directory.create(recursive: true);

    final List<String> fileNames = <String>[];
    final List<File> moved = <File>[];
    try {
      for (int index = 0; index < tempPaths.length; index++) {
        final String fileName = _newFileName(index);
        final File source = File(tempPaths[index]);
        final File target = File(p.join(directory.path, fileName));
        await _moveOrCopy(source, target);
        moved.add(target);
        fileNames.add(fileName);
      }
      return fileNames;
    } on Object catch (error) {
      for (final File file in moved) {
        try {
          if (await file.exists()) await file.delete();
        } on FileSystemException {
          // Best effort; start-up cleanup removes stale files.
        }
      }
      throw OrderPhotoFailed(error);
    }
  }

  /// Moves one temp photo into the order folder and returns its file name.
  Future<String> moveOneTempIntoOrder(int orderId, String tempPath) async {
    final Directory directory = await orderDirectory(orderId);
    await directory.create(recursive: true);
    final String fileName = _newFileName(0);
    await _moveOrCopy(
      File(tempPath),
      File(p.join(directory.path, fileName)),
    );
    return fileName;
  }

  String _newFileName(int index) {
    final int stamp = DateTime.now().microsecondsSinceEpoch;
    return index == 0 ? '$stamp.jpg' : '${stamp}_$index.jpg';
  }

  /// Renames a file and falls back to a copy when the temp and documents
  /// folders are on different volumes.
  Future<void> _moveOrCopy(File source, File target) async {
    try {
      await source.rename(target.path);
    } on FileSystemException {
      await source.copy(target.path);
      try {
        if (await source.exists()) await source.delete();
      } on FileSystemException {
        // The start-up cleanup removes the temp file later.
      }
    }
  }

  /// Deletes one stored photo file, ignoring a missing file.
  Future<void> deleteFile(int orderId, String fileName) async {
    try {
      final File file = await fileFor(orderId, fileName);
      if (await file.exists()) await file.delete();
    } on Object catch (error) {
      debugPrint('Could not delete order photo $fileName: $error');
    }
  }

  /// Removes every file of one order (called after the order is deleted).
  Future<void> deleteOrderFolder(int orderId) async {
    try {
      final Directory directory = await orderDirectory(orderId);
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } on Object catch (error) {
      debugPrint('Could not delete order photo folder $orderId: $error');
    }
  }

  /// Removes leftover wizard photos older than [tempMaxAge].
  ///
  /// Runs at start-up without being awaited so the splash is never blocked.
  Future<void> cleanupTempPhotos({DateTime? now}) async {
    try {
      final Directory temp = await _tempDirectory();
      if (!await temp.exists()) return;
      final DateTime cutoff = (now ?? DateTime.now()).subtract(tempMaxAge);
      await for (final FileSystemEntity entity in temp.list()) {
        try {
          final FileStat stat = await entity.stat();
          if (!stat.modified.isBefore(cutoff)) continue;
          if (entity is Directory) {
            await entity.delete(recursive: true);
          } else {
            await entity.delete();
          }
        } on FileSystemException {
          // In use; the next launch tries again.
        }
      }
    } on Object catch (error) {
      debugPrint('Order photo temp cleanup failed: $error');
    }
  }

  /// Removes photo folders whose order no longer exists.
  ///
  /// Covers deletes that happened outside the order repository (for example
  /// deleting a customer removes their orders by cascade).
  Future<void> cleanupOrphanFolders(Set<int> existingOrderIds) async {
    try {
      final Directory documents = await _documentsDirectory();
      final Directory root = Directory(p.join(documents.path, rootFolder));
      if (!await root.exists()) return;
      await for (final FileSystemEntity entity in root.list()) {
        if (entity is! Directory) continue;
        final int? orderId = int.tryParse(p.basename(entity.path));
        if (orderId == null || existingOrderIds.contains(orderId)) continue;
        try {
          await entity.delete(recursive: true);
        } on FileSystemException {
          // Next launch tries again.
        }
      }
    } on Object catch (error) {
      debugPrint('Order photo orphan cleanup failed: $error');
    }
  }

  /// Start-up housekeeping: stale wizard photos and folders of deleted orders.
  ///
  /// Call without awaiting so the splash is never blocked.
  Future<void> cleanupAtStartup() async {
    await cleanupTempPhotos();
    try {
      final Set<int> ids = await DatabaseHelper.instance.getOrderIds();
      await cleanupOrphanFolders(ids);
    } on Object catch (error) {
      debugPrint('Order photo orphan cleanup skipped: $error');
    }
  }

  /// Deletes temp files when the wizard is discarded.
  Future<void> deleteTempFiles(Iterable<String> paths) async {
    for (final String path in paths) {
      try {
        final File file = File(path);
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // Start-up cleanup catches anything left behind.
      }
    }
  }

  /// Saves one temp photo directly to an existing order.
  Future<OrderPhoto> addToOrder(int orderId, String tempPath) async {
    final DatabaseHelper database = DatabaseHelper.instance;
    final int count = await database.getOrderPhotoCount(orderId);
    if (count >= maxPhotos) throw const OrderPhotoLimitReached();

    final String fileName = await moveOneTempIntoOrder(orderId, tempPath);
    final OrderPhoto photo = OrderPhoto(
      orderId: orderId,
      fileName: fileName,
      sortOrder: count,
      createdAt: DateTime.now(),
    );
    try {
      final int id = await database.insertOrderPhoto(photo);
      return photo.copyWith(id: id);
    } on Object {
      // Keep the folder in sync if the row could not be written.
      await deleteFile(orderId, fileName);
      rethrow;
    }
  }

  /// Deletes one photo row and its file.
  Future<void> removePhoto(OrderPhoto photo) async {
    final int? id = photo.id;
    if (id != null) await DatabaseHelper.instance.deleteOrderPhotoRow(id);
    await deleteFile(photo.orderId, photo.fileName);
  }

  Future<Directory> _tempDirectory() async {
    final Directory cache = await _temporaryDirectory();
    final Directory directory = Directory(p.join(cache.path, tempFolder));
    await directory.create(recursive: true);
    return directory;
  }
}
