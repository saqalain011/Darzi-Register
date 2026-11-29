import 'dart:io';

import 'package:darzi_register/services/shop_photo.dart';
import 'package:darzi_register/services/shop_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

class _FakePicker extends ShopPhotoPicker {
  _FakePicker(this.path);

  final String? path;
  int calls = 0;

  @override
  Future<XFile?> pick(ImageSource source) async {
    calls++;
    if (path == null) return null;
    return XFile(path!);
  }
}

class _FakeCompressor extends ShopPhotoCompressor {
  int calls = 0;
  int quality = 0;
  int minWidth = 0;

  @override
  Future<XFile?> compress(
    String sourcePath,
    String targetPath, {
    required int quality,
    required int minWidth,
    required int minHeight,
  }) async {
    calls++;
    this.quality = quality;
    this.minWidth = minWidth;
    File(targetPath).writeAsBytesSync(<int>[1, 2, 3]);
    return XFile(targetPath);
  }
}

void main() {
  late Directory directory;
  late String sourcePath;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('shop_photo_test');
    sourcePath = p.join(directory.path, 'source.jpg');
    File(sourcePath).writeAsBytesSync(<int>[1, 2]);
  });

  tearDown(() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  testWidgets('replace compresses, saves and deletes the old photo', (
    WidgetTester tester,
  ) async {
    final String oldPath = p.join(directory.path, 'old.jpg');
    File(oldPath).writeAsBytesSync(<int>[9]);
    final _FakePicker picker = _FakePicker(sourcePath);
    final _FakeCompressor compressor = _FakeCompressor();
    final ShopPhotoService service = ShopPhotoService(
      photoPicker: picker,
      photoCompressor: compressor,
      documentsDirectory: () async => directory,
    );

    final String saved = await service.replace(
      source: ImageSource.gallery,
      oldPath: oldPath,
    );

    expect(picker.calls, 1);
    expect(compressor.calls, 1);
    expect(compressor.quality, 80);
    expect(compressor.minWidth, ShopPhotoService.maxWidth);
    expect(saved, endsWith('.jpg'));
    expect(File(saved).existsSync(), isTrue);
    expect(File(oldPath).existsSync(), isFalse);
  });

  testWidgets('cancel does not compress or delete the old photo', (
    WidgetTester tester,
  ) async {
    final String oldPath = p.join(directory.path, 'old.jpg');
    File(oldPath).writeAsBytesSync(<int>[9]);
    final _FakeCompressor compressor = _FakeCompressor();
    final ShopPhotoService service = ShopPhotoService(
      photoPicker: _FakePicker(null),
      photoCompressor: compressor,
      documentsDirectory: () async => directory,
    );

    await expectLater(
      service.replace(source: ImageSource.camera, oldPath: oldPath),
      throwsA(isA<ShopPhotoCancelled>()),
    );

    expect(compressor.calls, 0);
    expect(File(oldPath).existsSync(), isTrue);
  });

  testWidgets('remove deletes the saved photo file', (
    WidgetTester tester,
  ) async {
    final String path = p.join(directory.path, 'saved.jpg');
    File(path).writeAsBytesSync(<int>[1]);

    await ShopProfileStore.deletePhotoFile(path);

    expect(File(path).existsSync(), isFalse);
  });
}
