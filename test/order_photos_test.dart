import 'dart:io';

import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/features/orders/orders_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:darzi_register/models/order.dart';
import 'package:darzi_register/models/order_photo.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/screens/order_detail_screen.dart';
import 'package:darzi_register/screens/order_photo_viewer_screen.dart';
import 'package:darzi_register/services/order_photo_service.dart';
import 'package:darzi_register/ui/design/app_icons.dart';
import 'package:darzi_register/widgets/order_card.dart';
import 'package:darzi_register/widgets/order_photo_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _dbName = 'order_photos_test.db';

Future<Order> _seedOrder({double advance = 0}) async {
  final int id = await DatabaseHelper.instance.saveCustomerBundle(
    customer: Customer(
      customerNo: 1,
      name: 'Bilal',
      phone: '03001234567',
      createdAt: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 1),
    ),
    measurements: const <MeasurementSet>[],
    order: Order(
      customerId: 0,
      garmentType: GarmentType.kameez,
      quantity: 1,
      price: 3000,
      deliveryDate: DateTime(2025, 2, 1),
      createdAt: DateTime(2025, 1, 1),
    ),
    advance: advance,
  );
  return (await DatabaseHelper.instance.getOrderById(id))!;
}

Future<void> _insertPhotos(Order order, int count) async {
  for (int i = 0; i < count; i++) {
    await DatabaseHelper.instance.insertOrderPhoto(
      OrderPhoto(
        orderId: order.id!,
        fileName: 'photo_$i.jpg',
        sortOrder: i,
        createdAt: DateTime(2025, 1, 2),
      ),
    );
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instance.resetForTests();
    DatabaseHelper.databaseNameOverride = _dbName;
    await deleteDatabase(p.join(await getDatabasesPath(), _dbName));
  });

  tearDown(() async {
    await DatabaseHelper.instance.resetForTests();
  });

  test('version 6 database upgrades with an order_photos table', () async {
    final String path = p.join(await getDatabasesPath(), _dbName);
    final Database old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 6,
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE customers (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              customer_no INTEGER NOT NULL DEFAULT 0,
              name TEXT NOT NULL,
              phone TEXT,
              created_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE orders (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              customer_id INTEGER NOT NULL,
              garment_type TEXT NOT NULL,
              quantity INTEGER NOT NULL,
              price REAL NOT NULL,
              delivery_date TEXT NOT NULL,
              status TEXT NOT NULL,
              notes TEXT,
              created_at TEXT NOT NULL,
              status_changed_at TEXT,
              order_date TEXT,
              total_amount REAL,
              delivered_at TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE payments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_id INTEGER NOT NULL,
              amount REAL NOT NULL,
              paid_on TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    await old.close();

    final Database upgraded = await DatabaseHelper.instance.database;
    final List<Map<String, Object?>> tables = await upgraded.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'order_photos'",
    );
    expect(tables, hasLength(1));

    final List<Map<String, Object?>> keys = await upgraded.rawQuery(
      'PRAGMA foreign_key_list(order_photos)',
    );
    expect(keys, isNotEmpty);
    expect(keys.first['table'], 'orders');
    expect(keys.first['on_delete'], 'CASCADE');
  });

  test('deleting an order removes its photo rows by cascade', () async {
    final Order order = await _seedOrder();
    await _insertPhotos(order, 2);
    expect(await DatabaseHelper.instance.getOrderPhotos(order.id!), hasLength(2));

    final OrdersRepository repository = OrdersRepository();
    await repository.deleteOrder(order.id!);

    expect(await DatabaseHelper.instance.getOrderPhotos(order.id!), isEmpty);
  });

  test('order queries include the photo count', () async {
    final Order order = await _seedOrder();
    await _insertPhotos(order, 2);

    final Order single = (await DatabaseHelper.instance.getOrderById(
      order.id!,
    ))!;
    expect(single.photoCount, 2);
    expect(single.hasPhotos, isTrue);

    final List<Order> all = await DatabaseHelper.instance.getOrders();
    expect(all.single.photoCount, 2);
  });

  test('a fourth photo is rejected by the repository', () async {
    final Order order = await _seedOrder();
    await _insertPhotos(order, 3);

    final OrdersRepository repository = OrdersRepository();
    await expectLater(
      repository.addPhoto(order.id!, 'missing-temp.jpg'),
      throwsA(isA<OrderPhotoLimitReached>()),
    );
    expect(await DatabaseHelper.instance.getOrderPhotos(order.id!), hasLength(3));
  });

  test('service compresses, moves and deletes order photos', () async {
    final Directory root = Directory.systemTemp.createTempSync('photos_test');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final Directory documents = Directory(p.join(root.path, 'documents'))
      ..createSync(recursive: true);
    final Directory cache = Directory(p.join(root.path, 'cache'))
      ..createSync(recursive: true);

    final Directory sourceDir = Directory(p.join(root.path, 'source'))
      ..createSync(recursive: true);
    final File source = File(p.join(sourceDir.path, 'pick.jpg'))
      ..writeAsBytesSync(<int>[1, 2, 3, 4]);

    final OrderPhotoService service = OrderPhotoService(
      picker: _FakePicker(source.path),
      compressor: const _FakeCompressor(),
      documentsDirectory: () async => documents,
      temporaryDirectory: () async => cache,
    );

    final String tempPath = await service.pickTempPhoto(ImageSource.gallery);
    expect(await File(tempPath).exists(), isTrue);
    expect(p.isWithin(cache.path, tempPath), isTrue);

    final List<String> names = await service.moveTempIntoOrder(7, <String>[
      tempPath,
    ]);
    expect(names, hasLength(1));
    final File stored = await service.fileFor(7, names.single);
    expect(await stored.exists(), isTrue);
    expect(await File(tempPath).exists(), isFalse);

    await service.deleteFile(7, names.single);
    expect(await stored.exists(), isFalse);

    await service.deleteOrderFolder(7);
    expect(await service.orderDirectory(7).then((Directory d) => d.exists()),
        isFalse);
  });

  test('saving a customer bundle moves photos in the same transaction', () async {
    final Directory root = Directory.systemTemp.createTempSync('photos_save');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final Directory documents = Directory(p.join(root.path, 'documents'))
      ..createSync(recursive: true);
    final Directory cache = Directory(p.join(root.path, 'cache'))
      ..createSync(recursive: true);
    final Directory tempFolder = Directory(
      p.join(cache.path, OrderPhotoService.tempFolder),
    )..createSync(recursive: true);

    final List<String> temps = <String>[
      (File(p.join(tempFolder.path, 'a.jpg'))
            ..writeAsBytesSync(<int>[1, 2]))
          .path,
      (File(p.join(tempFolder.path, 'b.jpg'))
            ..writeAsBytesSync(<int>[3, 4]))
          .path,
    ];
    final OrderPhotoService service = OrderPhotoService(
      picker: _FakePicker(''),
      compressor: const _FakeCompressor(),
      documentsDirectory: () async => documents,
      temporaryDirectory: () async => cache,
    );

    final int id = await DatabaseHelper.instance.saveCustomerBundle(
      customer: Customer(
        customerNo: 4,
        name: 'Sara',
        phone: '03007654321',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      ),
      measurements: const <MeasurementSet>[],
      order: Order(
        customerId: 0,
        garmentType: GarmentType.kameez,
        quantity: 1,
        price: 2000,
        deliveryDate: DateTime(2025, 3, 1),
        createdAt: DateTime(2025, 1, 1),
      ),
      onOrderCreated: (Transaction txn, int orderId) async {
        final List<String> names = await service.moveTempIntoOrder(
          orderId,
          temps,
        );
        await DatabaseHelper.instance.insertOrderPhotoFiles(
          txn,
          orderId,
          names,
        );
      },
    );

    final List<OrderPhoto> photos = await DatabaseHelper.instance
        .getOrderPhotos(id);
    expect(photos, hasLength(2));
    for (final OrderPhoto photo in photos) {
      expect(
        await service.fileFor(id, photo.fileName).then((File f) => f.exists()),
        isTrue,
      );
    }
    expect(File(temps.first).existsSync(), isFalse);
    expect(File(temps.last).existsSync(), isFalse);
  });

  test('start-up cleanup removes temp files older than one day', () async {
    final Directory root = Directory.systemTemp.createTempSync('photos_old');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final Directory documents = Directory(p.join(root.path, 'documents'))
      ..createSync(recursive: true);
    final Directory cache = Directory(p.join(root.path, 'cache'))
      ..createSync(recursive: true);
    final Directory tempFolder = Directory(
      p.join(cache.path, OrderPhotoService.tempFolder),
    )..createSync(recursive: true);

    final File oldFile = File(p.join(tempFolder.path, 'old.jpg'))
      ..writeAsBytesSync(<int>[1]);
    oldFile.setLastModifiedSync(
      DateTime.now().subtract(const Duration(days: 2)),
    );
    final File newFile = File(p.join(tempFolder.path, 'new.jpg'))
      ..writeAsBytesSync(<int>[1]);

    final OrderPhotoService service = OrderPhotoService(
      picker: _FakePicker(''),
      compressor: const _FakeCompressor(),
      documentsDirectory: () async => documents,
      temporaryDirectory: () async => cache,
    );
    await service.cleanupTempPhotos();

    expect(oldFile.existsSync(), isFalse);
    expect(newFile.existsSync(), isTrue);
  });

  testWidgets('wizard order step shows the Photos (optional) row', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const AddCustomerScreen(
          initialStep: 2,
          nextNumber: 1,
          usedNumbers: <int, String>{},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Photos (optional)'), findsOneWidget);
    expect(find.byType(OrderPhotoStrip), findsOneWidget);
    expect(find.byIcon(AppIcons.plus), findsOneWidget);
  });

  testWidgets('order detail shows the empty photos card', (
    WidgetTester tester,
  ) async {
    late Order order;
    await tester.runAsync(() async {
      order = await _seedOrder();
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: OrderDetailScreen(order: order),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('No photos yet'), findsOneWidget);
  });

  testWidgets('photo viewer shows the counter and confirms before deleting', (
    WidgetTester tester,
  ) async {
    int deleted = -1;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: OrderPhotoViewerScreen(
          paths: const <String>['missing-a.jpg', 'missing-b.jpg'],
          onDelete: (int index) async {
            deleted = index;
            return true;
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('1/2'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete photo?'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleted, 0);
    expect(find.text('1/1'), findsOneWidget);
  });

  testWidgets('order card shows the photo count badge', (
    WidgetTester tester,
  ) async {
    final Order order = Order.fake(0, DateTime(2025, 5, 5)).copyWith(
      photoCount: 2,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: OrderCard(order: order, onTap: () {}),
        ),
      ),
    );

    expect(find.text('2'), findsOneWidget);
  });
}

class _FakePicker extends OrderPhotoPicker {
  const _FakePicker(this.path);

  final String path;

  @override
  Future<XFile?> pick(ImageSource source) async => XFile(path);
}

class _FakeCompressor extends OrderPhotoCompressor {
  const _FakeCompressor();

  @override
  Future<XFile?> compress(
    String sourcePath,
    String targetPath, {
    required int quality,
    required int maxSide,
  }) async {
    await File(sourcePath).copy(targetPath);
    return XFile(targetPath);
  }
}
