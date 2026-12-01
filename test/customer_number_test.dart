import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _dbName = 'customers_number_test.db';

Future<Database> openAtVersion(int version) async {
  await DatabaseHelper.instance.resetForTests();
  DatabaseHelper.databaseNameOverride = _dbName;
  DatabaseHelper.databaseVersionOverride = version;
  return DatabaseHelper.instance.database;
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await deleteDatabase(p.join(await getDatabasesPath(), _dbName));
  });

  testWidgets('v3 migration backfills numbers, index and counter', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      final Database db = await openAtVersion(3);
      await db.insert('customers', <String, Object?>{
        'name': 'Zara',
        'created_at': '2025-03-01',
      });
      await db.insert('customers', <String, Object?>{
        'name': 'Ali',
        'created_at': '2025-01-01',
      });
      await db.insert('customers', <String, Object?>{
        'name': 'Hanif',
        'created_at': '2025-02-01',
      });

      final Database upgraded = await openAtVersion(4);
      final List<Map<String, Object?>> rows = await upgraded.query(
        'customers',
        columns: <String>['name', 'customer_no'],
        orderBy: 'customer_no ASC',
      );
      expect(
        rows.map((Map<String, Object?> row) => row['customer_no']).toList(),
        <Object?>[1, 2, 3],
      );
      expect(rows.first['name'], 'Ali');

      final int next = await DatabaseHelper.instance.nextCustomerNumber();
      expect(next, 4);

      final List<Map<String, Object?>> indexes = await upgraded.rawQuery(
        "PRAGMA index_list('customers')",
      );
      expect(
        indexes.any(
          (Map<String, Object?> row) =>
              row['name'] == 'idx_customers_customer_no' && row['unique'] == 1,
        ),
        isTrue,
      );
    });
  });

  testWidgets('counter never reuses a deleted number', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await openAtVersion(4);
      final Database db = await DatabaseHelper.instance.database;
      await db.delete('payments');
      await db.delete('orders');
      await db.delete('customers');
      await db.update(
        'app_meta',
        <String, Object?>{'value': '1'},
        where: 'key = ?',
        whereArgs: <Object?>['next_customer_no'],
      );
      await DatabaseHelper.instance.resetForTests();
      DatabaseHelper.databaseNameOverride = _dbName;
      await DatabaseHelper.instance.database;
      await DatabaseHelper.instance.nextCustomerNumber();

      final int first = await DatabaseHelper.instance.insertCustomer(
        Customer(name: 'One', createdAt: DateTime(2025)),
      );
      final Customer saved = (await DatabaseHelper.instance.getCustomer(
        first,
      ))!;
      expect(saved.customerNo, 1);
      expect(await DatabaseHelper.instance.nextCustomerNumber(), 2);

      await DatabaseHelper.instance.deleteCustomer(first);
      final int second = await DatabaseHelper.instance.insertCustomer(
        Customer(name: 'Two', createdAt: DateTime(2025)),
      );
      final Customer next = (await DatabaseHelper.instance.getCustomer(
        second,
      ))!;
      expect(next.customerNo, 2);
    });
  });

  testWidgets('manual number raises the counter and duplicates are rejected', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await openAtVersion(4);
      final Database db = await DatabaseHelper.instance.database;
      await db.delete('payments');
      await db.delete('orders');
      await db.delete('customers');
      await db.update(
        'app_meta',
        <String, Object?>{'value': '1'},
        where: 'key = ?',
        whereArgs: <Object?>['next_customer_no'],
      );

      await DatabaseHelper.instance.insertCustomer(
        Customer(name: 'Manual', customerNo: 100, createdAt: DateTime(2025)),
      );
      expect(await DatabaseHelper.instance.nextCustomerNumber(), 101);

      await expectLater(
        DatabaseHelper.instance.insertCustomer(
          Customer(name: 'Dup', customerNo: 100, createdAt: DateTime(2025)),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  testWidgets('wizard prefills next number and rejects duplicates', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await openAtVersion(4);
      final Database db = await DatabaseHelper.instance.database;
      await db.delete('payments');
      await db.delete('orders');
      await db.delete('customers');
      await db.update(
        'app_meta',
        <String, Object?>{'value': '1'},
        where: 'key = ?',
        whereArgs: <Object?>['next_customer_no'],
      );
      await DatabaseHelper.instance.insertCustomer(
        Customer(name: 'Existing', customerNo: 12, createdAt: DateTime(2025)),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AddCustomerScreen(
          nextNumber: 13,
          usedNumbers: <int, String>{12: 'Existing'},
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('More details'));
    await tester.pumpAndSettle();

    final Finder numberField = find.ancestor(
      of: find.text('Customer number'),
      matching: find.byType(TextFormField),
    );
    expect(numberField, findsOneWidget);
    expect(tester.widget<TextFormField>(numberField).controller!.text, '13');

    await tester.enterText(numberField, '12');
    await tester.enterText(find.byType(TextFormField).first, 'New Name');
    await tester.enterText(find.byType(TextFormField).at(1), '03001234567');
    final Finder nextButton = find.text('Next');
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('Number already used by Existing'), findsOneWidget);
  });
}
