import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'shop_profile.dart';

/// Camera permission was denied by the user or the platform.
class ShopPhotoDenied implements Exception {
  const ShopPhotoDenied();
}

/// The user cancelled the picker without choosing an image.
class ShopPhotoCancelled implements Exception {
  const ShopPhotoCancelled();
}

/// Abstraction so widget tests can supply a fake picker.
abstract class ShopPhotoPicker {
  const ShopPhotoPicker();
  Future<XFile?> pick(ImageSource source);
}

class DefaultShopPhotoPicker extends ShopPhotoPicker {
  DefaultShopPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<XFile?> pick(ImageSource source) => _picker.pickImage(source: source);
}

/// Abstraction so widget tests can verify compression was requested.
abstract class ShopPhotoCompressor {
  const ShopPhotoCompressor();
  Future<XFile?> compress(
    String sourcePath,
    String targetPath, {
    required int quality,
    required int minWidth,
    required int minHeight,
  });
}

class DefaultShopPhotoCompressor extends ShopPhotoCompressor {
  const DefaultShopPhotoCompressor();

  @override
  Future<XFile?> compress(
    String sourcePath,
    String targetPath, {
    required int quality,
    required int minWidth,
    required int minHeight,
  }) {
    return FlutterImageCompress.compressAndGetFile(
      sourcePath,
      targetPath,
      quality: quality,
      minWidth: minWidth,
      minHeight: minHeight,
      format: CompressFormat.jpeg,
    );
  }
}

/// Picks, compresses and stores the shop photo in the documents directory.
class ShopPhotoService {
  ShopPhotoService({
    ShopPhotoPicker? photoPicker,
    ShopPhotoCompressor? photoCompressor,
    Future<Directory> Function()? documentsDirectory,
  }) : picker = photoPicker ?? DefaultShopPhotoPicker(),
       compressor = photoCompressor ?? const DefaultShopPhotoCompressor(),
       directory = documentsDirectory ?? getApplicationDocumentsDirectory;

  static final ShopPhotoService instance = ShopPhotoService(
    photoPicker: DefaultShopPhotoPicker(),
    photoCompressor: const DefaultShopPhotoCompressor(),
    documentsDirectory: getApplicationDocumentsDirectory,
  );

  final ShopPhotoPicker picker;
  final ShopPhotoCompressor compressor;
  final Future<Directory> Function() directory;

  static const int maxWidth = 1280;
  static const int targetBytes = 200 * 1024;

  /// Returns the saved path. The caller stores it in [ShopProfile.photoPath].
  Future<String> replace({
    required ImageSource source,
    String oldPath = '',
  }) async {
    final XFile? picked;
    try {
      picked = await picker.pick(source);
    } on Object catch (error) {
      final String code = error.toString().toLowerCase();
      if (code.contains('denied') || code.contains('permission')) {
        throw const ShopPhotoDenied();
      }
      rethrow;
    }
    if (picked == null) throw const ShopPhotoCancelled();

    final Directory directory = await this.directory();
    final String name =
        'shop_photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    String path = p.join(directory.path, name);

    for (final int quality in <int>[80, 70, 60, 50]) {
      final XFile? compressed = await compressor.compress(
        picked.path,
        path,
        quality: quality,
        minWidth: maxWidth,
        minHeight: maxWidth,
      );
      if (compressed == null) throw StateError('Photo compression failed');
      path = compressed.path;
      final int bytes = File(path).statSync().size;
      if (bytes <= targetBytes) break;
    }

    await ShopProfileStore.deletePhotoFile(oldPath);
    return path;
  }
}
