import 'dart:io';

import 'package:darzi_register/db/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _dbName = 'snapshot_test.db';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await deleteDatabase(p.join(await getDatabasesPath(), _dbName));
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.resetForTests();
    DatabaseHelper.databaseNameOverride = 'darzi_register.db';
    await deleteDatabase(p.join(await getDatabasesPath(), _dbName));
  });

  testWidgets('snapshotTo writes a readable copy of every row', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await DatabaseHelper.instance.resetForTests();
      DatabaseHelper.databaseNameOverride = _dbName;
      final Database db = await DatabaseHelper.instance.database;
      await db.insert('customers', <String, Object?>{
        'name': 'Ali',
        'customer_no': 1,
        'created_at': DateTime(2026, 1, 1).toIso8601String(),
      });
      await db.insert('customers', <String, Object?>{
        'name': 'Zara',
        'customer_no': 2,
        'created_at': DateTime(2026, 1, 2).toIso8601String(),
      });
      expect(await DatabaseHelper.instance.customerCount(), 2);

      // The backup writes into a temporary directory, never next to the live
      // database file.
      final Directory temp = await Directory.systemTemp.createTemp('snap');
      addTearDown(() async {
        try {
          await temp.delete(recursive: true);
        } on FileSystemException {
          // Nothing to clean up.
        }
      });
      final File target = File(p.join(temp.path, 'snapshot.db'));

      await DatabaseHelper.instance.snapshotTo(target);
      expect(await target.exists(), isTrue);
      expect(await target.length(), greaterThan(0));

      final Database copy = await openDatabase(target.path, readOnly: true);
      try {
        final List<Map<String, Object?>> rows = await copy.query('customers');
        expect(rows, hasLength(2));
        expect(
          rows.map((Map<String, Object?> row) => row['name']),
          containsAll(<String>['Ali', 'Zara']),
        );
      } finally {
        await copy.close();
      }

      // The live database is untouched by the snapshot.
      expect(await DatabaseHelper.instance.customerCount(), 2);
    });
  });
}
