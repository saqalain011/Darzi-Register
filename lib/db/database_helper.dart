import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/customer.dart';
import '../models/measurement_set.dart';
import '../models/order.dart';
import '../models/order_photo.dart';
import '../models/payment.dart';
import 'measurement_migration.dart';

/// Singleton that owns the app's SQLite database.
///
/// Usage: `DatabaseHelper.instance.getAllCustomers()`.
class DatabaseHelper {
  DatabaseHelper._();

  /// The one and only instance of this helper.
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'darzi_register.db';

  /// Test-only override so parallel widget tests can use isolated DB files.
  static String databaseNameOverride = _databaseName;
  static int? databaseVersionOverride;
  static const String _customersTable = 'customers';
  static const String _ordersTable = 'orders';
  static const String _paymentsTable = 'payments';
  static const String _measurementSetsTable = 'measurement_sets';
  static const String _orderPhotosTable = 'order_photos';
  static const String _metaTable = 'app_meta';
  static const String _nextCustomerNoKey = 'next_customer_no';

  /// Version 2 added orders/payments, 3 added measurement sets, 4 added
  /// customer numbers, 5 added status-change timestamps, 6 added the
  /// canonical order/payment date and total columns, 7 added order photos.
  static const int databaseVersion = 7;

  /// Called after every successful local write.
  ///
  /// The app wires this to the Google Drive backup in main(); tests leave it
  /// null so they never touch the network.
  static void Function()? onLocalWrite;

  static void _afterWrite() {
    final void Function()? listener = onLocalWrite;
    if (listener == null) return;
    try {
      listener();
    } catch (error) {
      debugPrint('Local write listener failed: $error');
    }
  }

  /// Absolute path of the live SQLite file.
  Future<String> databaseFilePath() async =>
      p.join(await getDatabasesPath(), databaseNameOverride);

  /// Writes a consistent snapshot with `VACUUM INTO`, never by copying the
  /// live file. The caller owns [target] and may delete it afterwards.
  Future<void> snapshotTo(File target) async {
    final Database db = await database;
    if (await target.exists()) await target.delete();
    await db.execute('VACUUM INTO ?', <Object?>[target.path]);
  }

  /// Closes the handle before a restore replaces the file on disk.
  Future<void> closeForRestore() async {
    final Database? db = _database;
    _database = null;
    if (db != null) await db.close();
  }

  /// Number of locally saved customers (used by the empty-phone checks).
  Future<int> customerCount() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_customersTable',
    );
    return (rows.first['count'] as num?)?.toInt() ?? 0;
  }

  /// Opened lazily on first use and reused afterwards.
  Database? _database;

  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  /// Test-only: closes and forgets the cached database handle.
  Future<void> resetForTests() async {
    await _database?.close();
    _database = null;
    databaseVersionOverride = null;
  }

  /// Opens (and, on first run, creates) the database file.
  Future<Database> _openDatabase() async {
    final String path = p.join(await getDatabasesPath(), databaseNameOverride);

    return openDatabase(
      path,
      version: databaseVersionOverride ?? databaseVersion,
      onConfigure: (Database db) async {
        // Needed for the ON DELETE CASCADE rules below.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        await _createCustomersTable(db, withCustomerNo: version >= 4);
        if (version >= 4) {
          await _createCustomerNumberIndex(db);
          await _createMetaTable(db);
          await _setNextCustomerNumber(db, 1);
        }
        await _createOrderTables(db);
        await _createOrderPhotosTable(db);
        await _createMeasurementSetsTable(db);
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          // Existing customer rows are kept; only the new tables are added.
          await _createOrderTables(db);
        }
        if (oldVersion < 3) {
          // The eight legacy measurement columns stay in place as a backup.
          await _addUpdatedAtColumn(db);
          await _createMeasurementSetsTable(db);
          await _backfillUpdatedAt(db);
          await _backfillLegacyMeasurements(db);
        }
        if (oldVersion < 4) {
          await _migrateCustomerNumbers(db);
        }
        if (oldVersion < 5) {
          final List<Map<String, Object?>> columns = await db.rawQuery(
            'PRAGMA table_info($_ordersTable)',
          );
          final bool hasStatusChangedAt = columns.any(
            (Map<String, Object?> column) =>
                column['name'] == 'status_changed_at',
          );
          if (!hasStatusChangedAt) {
            await db.execute(
              'ALTER TABLE $_ordersTable ADD COLUMN status_changed_at TEXT',
            );
          }
          await db.execute(
            'UPDATE $_ordersTable '
            'SET status_changed_at = created_at '
            'WHERE status_changed_at IS NULL',
          );
        }
        if (oldVersion < 6) {
          await _migrateOrderAndPaymentColumns(db);
        }
        if (oldVersion < 7) {
          // Existing orders, payments and customers are left untouched.
          await _createOrderPhotosTable(db);
        }
      },
    );
  }

  /// Creates the customers table.
  Future<void> _createCustomersTable(
    Database db, {
    bool withCustomerNo = true,
  }) async {
    await db.execute('''
      CREATE TABLE $_customersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ${withCustomerNo ? 'customer_no INTEGER NOT NULL DEFAULT 0,' : ''}
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        length REAL,
        chest REAL,
        waist REAL,
        shoulder REAL,
        sleeve REAL,
        neck REAL,
        shalwar_length REAL,
        bottom_opening REAL
      )
    ''');
  }

  Future<void> _createCustomerNumberIndex(Database db) async {
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_customers_customer_no '
      'ON $_customersTable (customer_no)',
    );
  }

  Future<void> _createMetaTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_metaTable (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _setNextCustomerNumber(DatabaseExecutor db, int value) async {
    await db.insert(_metaTable, <String, Object?>{
      'key': _nextCustomerNoKey,
      'value': '$value',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Adds customer_no, backfills 1..n by creation order and sets the counter.
  Future<void> _migrateCustomerNumbers(Database db) async {
    await _createMetaTable(db);
    await db.execute(
      'ALTER TABLE $_customersTable ADD COLUMN customer_no INTEGER',
    );
    final List<Map<String, Object?>> rows = await db.query(
      _customersTable,
      columns: <String>['id'],
      orderBy: 'created_at ASC, id ASC',
    );
    for (int index = 0; index < rows.length; index++) {
      await db.update(
        _customersTable,
        <String, Object?>{'customer_no': index + 1},
        where: 'id = ?',
        whereArgs: <Object?>[rows[index]['id']],
      );
    }
    await _createCustomerNumberIndex(db);
    final List<Map<String, Object?>> maxRows = await db.rawQuery(
      'SELECT MAX(customer_no) AS max_no FROM $_customersTable',
    );
    final int maxNo = (maxRows.first['max_no'] as num?)?.toInt() ?? 0;
    await _setNextCustomerNumber(db, maxNo + 1);
  }

  /// Reads the persistent next customer number (1 when unset).
  Future<int> nextCustomerNumber() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _metaTable,
      columns: <String>['value'],
      where: 'key = ?',
      whereArgs: <Object?>[_nextCustomerNoKey],
      limit: 1,
    );
    if (rows.isEmpty) return 1;
    return int.tryParse((rows.first['value'] as String?) ?? '') ?? 1;
  }

  /// True when [number] belongs to another customer.
  Future<bool> isCustomerNumberUsed(int number, {int? excludeId}) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _customersTable,
      columns: <String>['id'],
      where: excludeId == null
          ? 'customer_no = ?'
          : 'customer_no = ? AND id != ?',
      whereArgs: excludeId == null
          ? <Object?>[number]
          : <Object?>[number, excludeId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Creates the orders and payments tables and their indexes.
  ///
  /// Deleting a customer cascades to their orders, and deleting an order
  /// cascades to its payments.
  Future<void> _createOrderTables(Database db) async {
    await db.execute('''
      CREATE TABLE $_ordersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        garment_type TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        price REAL NOT NULL,
        delivery_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        notes TEXT,
        created_at TEXT NOT NULL,
        order_date TEXT,
        delivered_at TEXT,
        status_changed_at TEXT,
        total_amount REAL,
        FOREIGN KEY (customer_id) REFERENCES $_customersTable (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $_paymentsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        customer_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        paid_on TEXT NOT NULL,
        paid_at TEXT,
        note TEXT,
        FOREIGN KEY (order_id) REFERENCES $_ordersTable (id)
          ON DELETE CASCADE,
        FOREIGN KEY (customer_id) REFERENCES $_customersTable (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_orders_customer ON $_ordersTable (customer_id)',
    );
    await db.execute(
      'CREATE INDEX idx_payments_order ON $_paymentsTable (order_id)',
    );
  }

  /// Creates the per-order photo table.
  ///
  /// Photos cascade with their order and the file name is relative, so the
  /// rows stay valid when the files are restored on another phone.
  Future<void> _createOrderPhotosTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_orderPhotosTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        file_name TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES $_ordersTable (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_order_photos_order
      ON $_orderPhotosTable (order_id, sort_order)
    ''');
  }

  /// Creates the measurement sets table and its indexes.
  ///
  /// Numeric values and style choices are stored as JSON so new measurement
  /// fields do not require a schema change.
  Future<void> _createMeasurementSetsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_measurementSetsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        garment_type TEXT NOT NULL,
        measured_on TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        values_json TEXT NOT NULL DEFAULT '{}',
        styles_json TEXT NOT NULL DEFAULT '{}',
        notes TEXT,
        FOREIGN KEY (customer_id) REFERENCES $_customersTable (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS idx_measurement_sets_customer_garment
      ON $_measurementSetsTable (customer_id, garment_type)
    ''');
  }

  /// Adds `updated_at` when upgrading a version 2 database.
  Future<void> _addUpdatedAtColumn(Database db) async {
    final List<Map<String, Object?>> columns = await db.rawQuery(
      'PRAGMA table_info($_customersTable)',
    );
    final bool exists = columns.any(
      (Map<String, Object?> column) => column['name'] == 'updated_at',
    );
    if (!exists) {
      await db.execute(
        'ALTER TABLE $_customersTable ADD COLUMN updated_at TEXT',
      );
    }
  }

  /// Gives existing customers a meaningful last-modified date.
  Future<void> _backfillUpdatedAt(Database db) async {
    await db.execute(
      'UPDATE $_customersTable SET updated_at = created_at '
      'WHERE updated_at IS NULL',
    );
  }

  /// Copies the old measurement columns into the new JSON sets.
  ///
  /// The insert is idempotent: if a set already exists (for example after an
  /// interrupted upgrade), it is kept and no data is overwritten.
  Future<void> _backfillLegacyMeasurements(Database db) async {
    final List<Map<String, Object?>> rows = await db.query(_customersTable);
    for (final Map<String, Object?> row in rows) {
      for (final MeasurementSet set in buildLegacyMeasurementSets(row)) {
        await db.insert(
          _measurementSetsTable,
          set.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }
  }

  /// Adds the v6 columns without touching existing data.
  ///
  /// The legacy `created_at`, `price` and `paid_on` columns stay in place and
  /// keep working; the new columns are only aliases used by the detail screens.
  Future<void> _migrateOrderAndPaymentColumns(Database db) async {
    final List<Map<String, Object?>> orderColumns = await db.rawQuery(
      'PRAGMA table_info($_ordersTable)',
    );
    final Set<String> orderNames = orderColumns
        .map((Map<String, Object?> column) => column['name'] as String)
        .toSet();
    if (!orderNames.contains('order_date')) {
      await db.execute('ALTER TABLE $_ordersTable ADD COLUMN order_date TEXT');
    }
    if (!orderNames.contains('total_amount')) {
      await db.execute(
        'ALTER TABLE $_ordersTable ADD COLUMN total_amount REAL',
      );
    }
    if (!orderNames.contains('delivered_at')) {
      await db.execute(
        'ALTER TABLE $_ordersTable ADD COLUMN delivered_at TEXT',
      );
    }
    await db.execute(
      'UPDATE $_ordersTable SET order_date = created_at '
      'WHERE order_date IS NULL',
    );
    await db.execute(
      'UPDATE $_ordersTable SET total_amount = price '
      'WHERE total_amount IS NULL',
    );
    await db.execute(
      'UPDATE $_ordersTable SET delivered_at = status_changed_at '
      'WHERE delivered_at IS NULL AND status = ?',
      <Object?>[OrderStatus.delivered],
    );

    final List<Map<String, Object?>> paymentColumns = await db.rawQuery(
      'PRAGMA table_info($_paymentsTable)',
    );
    final bool hasPaidAt = paymentColumns.any(
      (Map<String, Object?> column) => column['name'] == 'paid_at',
    );
    if (!hasPaidAt) {
      await db.execute('ALTER TABLE $_paymentsTable ADD COLUMN paid_at TEXT');
    }
    await db.execute(
      'UPDATE $_paymentsTable SET paid_at = paid_on WHERE paid_at IS NULL',
    );
  }

  // ---------------------------------------------------------------------------
  // Customers
  // ---------------------------------------------------------------------------

  /// Builds a customer row and stamps `updated_at` for a new save.
  Map<String, Object?> _customerRow(Customer customer) {
    final Map<String, Object?> row = customer.toMap();
    row['updated_at'] = DateTime.now().toIso8601String();
    return row;
  }

  /// Inserts a new customer and returns the generated id.
  ///
  /// The number assignment and counter increment happen in one transaction.
  Future<int> insertCustomer(Customer customer) async {
    final Database db = await database;
    final int id = await db.transaction<int>((Transaction txn) async {
      final List<Map<String, Object?>> rows = await txn.query(
        _metaTable,
        columns: <String>['value'],
        where: 'key = ?',
        whereArgs: <Object?>[_nextCustomerNoKey],
        limit: 1,
      );
      final String? saved = rows.isEmpty
          ? null
          : rows.first['value'] as String?;
      final int next = int.tryParse(saved ?? '') ?? 1;
      final int number = customer.customerNo > 0 ? customer.customerNo : next;
      final Map<String, Object?> row = _customerRow(
        customer.copyWith(customerNo: number),
      );
      final int id = await txn.insert(_customersTable, row);
      if (number >= next) await _setNextCustomerNumber(txn, number + 1);
      return id;
    });
    _afterWrite();
    return id;
  }

  /// Updates an existing customer (matched by id).
  Future<int> updateCustomer(Customer customer) async {
    final Database db = await database;
    final int updated = await db.transaction<int>((Transaction txn) async {
      final int updated = await txn.update(
        _customersTable,
        _customerRow(customer),
        where: 'id = ?',
        whereArgs: <Object?>[customer.id],
      );
      final int next = await nextCustomerNumber();
      if (customer.customerNo >= next) {
        await _setNextCustomerNumber(txn, customer.customerNo + 1);
      }
      return updated;
    });
    _afterWrite();
    return updated;
  }

  /// Deletes the customer with [id]. Their orders and payments are removed
  /// as well by the database's cascade rules.
  Future<int> deleteCustomer(int id) async {
    final Database db = await database;
    final int deleted = await db.delete(
      _customersTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return deleted;
  }

  /// Returns every customer, sorted by name.
  Future<List<Customer>> getAllCustomers() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _customersTable,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Customer.fromMap).toList();
  }

  /// Every customer with joined `has_orders` and clamped `due` values.
  Future<List<Customer>> getCustomersWithSummary() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT c.*,
             EXISTS(SELECT 1 FROM $_ordersTable o WHERE o.customer_id = c.id)
               AS has_orders,
             COALESCE((
               SELECT SUM(
                 CASE WHEN o.price - COALESCE(p.paid, 0) > 0
                      THEN o.price - COALESCE(p.paid, 0) ELSE 0 END
               )
               FROM $_ordersTable o
               LEFT JOIN (
                 SELECT order_id, SUM(amount) AS paid
                 FROM $_paymentsTable GROUP BY order_id
               ) p ON p.order_id = o.id
               WHERE o.customer_id = c.id
             ), 0) AS due
      FROM $_customersTable c
      ORDER BY c.name COLLATE NOCASE ASC
    ''');
    return rows.map(Customer.fromMap).toList();
  }

  /// Searches customers whose name or phone contains [query].
  ///
  /// An empty query simply returns all customers.
  Future<List<Customer>> searchCustomers(String query) async {
    final String term = query.trim();
    if (term.isEmpty) return getAllCustomers();

    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _customersTable,
      where: 'name LIKE ? OR phone LIKE ?',
      whereArgs: <Object?>['%$term%', '%$term%'],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Customer.fromMap).toList();
  }

  /// Returns one customer by [id], or null when it does not exist.
  Future<Customer?> getCustomer(int id) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _customersTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : Customer.fromMap(rows.first);
  }

  // ---------------------------------------------------------------------------
  // Measurement sets
  // ---------------------------------------------------------------------------

  /// Returns every measurement set of one customer.
  ///
  /// If the new table has no rows for this customer, the old columns on the
  /// customer row are converted on the fly so legacy data stays visible.
  Future<List<MeasurementSet>> getMeasurementSets(int customerId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _measurementSetsTable,
      where: 'customer_id = ?',
      whereArgs: <Object?>[customerId],
      orderBy: 'garment_type ASC, id ASC',
    );

    final List<MeasurementSet> sets = rows.map(MeasurementSet.fromMap).toList();
    if (sets.isNotEmpty) return sets;

    final Customer? customer = await getCustomer(customerId);
    if (customer == null) return <MeasurementSet>[];
    return buildLegacyMeasurementSets(customer.toMap());
  }

  /// Returns one garment's measurement set, or null when it is not recorded.
  Future<MeasurementSet?> getMeasurementSet(
    int customerId,
    String garmentType,
  ) async {
    final List<MeasurementSet> sets = await getMeasurementSets(customerId);
    for (final MeasurementSet set in sets) {
      if (set.garmentType == garmentType) return set;
    }
    return null;
  }

  /// Inserts a new set or updates the existing set for the same garment.
  Future<int> upsertMeasurementSet(MeasurementSet set) async {
    final Database db = await database;
    final int id = await _upsertMeasurementSet(db, set);
    _afterWrite();
    return id;
  }

  /// Transaction-safe version of [upsertMeasurementSet].
  Future<int> _upsertMeasurementSet(
    DatabaseExecutor db,
    MeasurementSet set,
  ) async {
    final List<Map<String, Object?>> rows = await db.query(
      _measurementSetsTable,
      columns: <String>['id'],
      where: 'customer_id = ? AND garment_type = ?',
      whereArgs: <Object?>[set.customerId, set.garmentType],
      limit: 1,
    );

    final Map<String, Object?> row = set.toMap()..remove('id');

    if (rows.isNotEmpty) {
      final int id = (rows.first['id'] as num).toInt();
      await db.update(
        _measurementSetsTable,
        row,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      return id;
    }

    return db.insert(_measurementSetsTable, row);
  }

  /// Deletes one measurement set by id.
  Future<int> deleteMeasurementSet(int id) async {
    final Database db = await database;
    final int deleted = await db.delete(
      _measurementSetsTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return deleted;
  }

  /// Saves a customer, their measurement sets, and an optional first order.
  ///
  /// Everything is written in one transaction, so the wizard cannot leave a
  /// customer saved without their measurements (or vice versa).
  Future<int> saveCustomerBundle({
    required Customer customer,
    required List<MeasurementSet> measurements,
    Order? order,
    double advance = 0,
    Future<void> Function(Transaction txn, int orderId)? onOrderCreated,
  }) async {
    final Database db = await database;
    final int customerId = await db.transaction<int>((Transaction txn) async {
      late final int customerId;
      final List<Map<String, Object?>> metaRows = await txn.query(
        _metaTable,
        columns: <String>['value'],
        where: 'key = ?',
        whereArgs: <Object?>[_nextCustomerNoKey],
        limit: 1,
      );
      final String? saved = metaRows.isEmpty
          ? null
          : metaRows.first['value'] as String?;
      final int next = int.tryParse(saved ?? '') ?? 1;
      final int number = customer.customerNo > 0 ? customer.customerNo : next;
      final Customer numbered = customer.copyWith(customerNo: number);

      if (customer.id == null) {
        customerId = await txn.insert(_customersTable, _customerRow(numbered));
      } else {
        customerId = customer.id!;
        final int updated = await txn.update(
          _customersTable,
          _customerRow(numbered),
          where: 'id = ?',
          whereArgs: <Object?>[customerId],
        );
        if (updated == 0) {
          throw StateError('Customer $customerId no longer exists');
        }
      }

      if (number >= next) await _setNextCustomerNumber(txn, number + 1);

      for (final MeasurementSet set in measurements) {
        await _upsertMeasurementSet(txn, set.copyWith(customerId: customerId));
      }

      if (order != null) {
        final int orderId = await txn.insert(
          _ordersTable,
          order.copyWith(customerId: customerId).toMap(),
        );
        // Photos are moved and inserted inside the same transaction.
        if (onOrderCreated != null) await onOrderCreated(txn, orderId);
        if (advance > 0) {
          final Payment payment = Payment(
            orderId: orderId,
            customerId: customerId,
            amount: advance,
            paidOn: DateTime.now(),
          );
          await txn.insert(_paymentsTable, payment.toMap());
        }
      }

      return customerId;
    });
    _afterWrite();
    return customerId;
  }

  /// Deletes every locally stored app record. Used by account deletion.
  Future<void> deleteAllData() async {
    final Database db = await database;
    await db.transaction<void>((Transaction txn) async {
      await txn.delete(_orderPhotosTable);
      await txn.delete(_paymentsTable);
      await txn.delete(_ordersTable);
      await txn.delete(_measurementSetsTable);
      await txn.delete(_customersTable);
      // Reset the customer number counter so the next account starts at 1.
      await txn.delete(_metaTable);
    });
    _afterWrite();
  }

  // ---------------------------------------------------------------------------
  // Orders
  // ---------------------------------------------------------------------------

  /// Inserts a new order and returns the generated id.
  Future<int> insertOrder(Order order) async {
    final Database db = await database;
    final int id = await db.insert(_ordersTable, order.toMap());
    _afterWrite();
    return id;
  }

  /// Inserts a new order and, when [advance] is greater than zero, records it
  /// as the order's first payment. Both writes happen in one transaction.
  Future<int> insertOrderWithAdvance(
    Order order,
    double advance, {
    Future<void> Function(Transaction txn, int orderId)? onOrderCreated,
  }) async {
    final Database db = await database;
    final int orderId = await db.transaction<int>((Transaction txn) async {
      final int orderId = await txn.insert(_ordersTable, order.toMap());
      if (onOrderCreated != null) await onOrderCreated(txn, orderId);
      if (advance > 0) {
        final Payment payment = Payment(
          orderId: orderId,
          customerId: order.customerId,
          amount: advance,
          paidOn: DateTime.now(),
        );
        await txn.insert(_paymentsTable, payment.toMap());
      }
      return orderId;
    });
    _afterWrite();
    return orderId;
  }

  /// Updates an existing order (matched by id).
  ///
  /// Payments are moved to the new customer too, so their customer id always
  /// matches the order's.
  Future<int> updateOrder(Order order) async {
    final int? id = order.id;
    if (id == null) return 0;

    final Database db = await database;
    final int updated = await db.transaction<int>((Transaction txn) async {
      final List<Map<String, Object?>> oldRows = await txn.query(
        _ordersTable,
        columns: <String>['status'],
        where: 'id = ?',
        whereArgs: <Object?>[id],
        limit: 1,
      );
      final bool statusChanged =
          oldRows.isNotEmpty && oldRows.first['status'] != order.status;
      final Map<String, Object?> row = order.toMap();
      if (statusChanged) {
        row['status_changed_at'] = DateTime.now().toIso8601String();
      }
      final int updated = await txn.update(
        _ordersTable,
        row,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.update(
        _paymentsTable,
        <String, Object?>{'customer_id': order.customerId},
        where: 'order_id = ?',
        whereArgs: <Object?>[id],
      );
      return updated;
    });
    _afterWrite();
    return updated;
  }

  /// Updates only the status of an order.
  Future<int> setOrderStatus(int id, String status) async {
    final Database db = await database;
    final String now = DateTime.now().toIso8601String();
    final int updated = await db.update(
      _ordersTable,
      <String, Object?>{
        'status': status,
        'status_changed_at': now,
        if (status == OrderStatus.delivered) 'delivered_at': now,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return updated;
  }

  /// Records a payment and marks the order delivered in one transaction.
  Future<void> receivePaymentAndDeliver(
    Order order,
    double amount,
    DateTime paidOn,
    String note,
  ) async {
    final int? id = order.id;
    if (id == null) throw StateError('Order must be saved before delivery');
    final Database db = await database;
    await db.transaction<void>((Transaction txn) async {
      await txn.insert(
        _paymentsTable,
        Payment(
          orderId: id,
          customerId: order.customerId,
          amount: amount,
          paidOn: paidOn,
          note: note,
        ).toMap(),
      );
      await txn.update(
        _ordersTable,
        <String, Object?>{
          'status': OrderStatus.delivered,
          'status_changed_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
    _afterWrite();
  }

  /// Deletes the order with [id]. Its payments and photo rows are removed by
  /// the cascade rules; the caller removes the photo folder.
  Future<int> deleteOrder(int id) async {
    final Database db = await database;
    final int deleted = await db.delete(
      _ordersTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return deleted;
  }

  /// Returns the photos of one order, oldest first.
  Future<List<OrderPhoto>> getOrderPhotos(int orderId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _orderPhotosTable,
      where: 'order_id = ?',
      whereArgs: <Object?>[orderId],
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(OrderPhoto.fromMap).toList();
  }

  /// Number of photos stored for one order.
  Future<int> getOrderPhotoCount(int orderId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_orderPhotosTable WHERE order_id = ?',
      <Object?>[orderId],
    );
    return (rows.first['count'] as num?)?.toInt() ?? 0;
  }

  /// Inserts one photo row and returns its id.
  Future<int> insertOrderPhoto(OrderPhoto photo) async {
    final Database db = await database;
    final int id = await db.insert(_orderPhotosTable, photo.toMap());
    _afterWrite();
    return id;
  }

  /// Inserts photo rows inside an existing transaction.
  Future<void> insertOrderPhotoFiles(
    DatabaseExecutor db,
    int orderId,
    List<String> fileNames,
  ) async {
    for (int index = 0; index < fileNames.length; index++) {
      await db.insert(
        _orderPhotosTable,
        OrderPhoto(
          orderId: orderId,
          fileName: fileNames[index],
          sortOrder: index,
          createdAt: DateTime.now(),
        ).toMap(),
      );
    }
  }

  /// Deletes one photo row by id.
  Future<int> deleteOrderPhotoRow(int id) async {
    final Database db = await database;
    final int deleted = await db.delete(
      _orderPhotosTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return deleted;
  }

  /// Every stored photo, used by the Drive backup.
  Future<List<OrderPhoto>> getAllOrderPhotos() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _orderPhotosTable,
      orderBy: 'order_id ASC, sort_order ASC, id ASC',
    );
    return rows.map(OrderPhoto.fromMap).toList();
  }

  /// Ids of every order in the database (used by the start-up photo cleanup).
  Future<Set<int>> getOrderIds() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _ordersTable,
      columns: <String>['id'],
    );
    return rows
        .map((Map<String, Object?> row) => (row['id'] as num?)?.toInt())
        .whereType<int>()
        .toSet();
  }

  /// Ids of the orders that belong to one customer.
  Future<List<int>> getOrderIdsForCustomer(int customerId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _ordersTable,
      columns: <String>['id'],
      where: 'customer_id = ?',
      whereArgs: <Object?>[customerId],
    );
    return rows
        .map((Map<String, Object?> row) => (row['id'] as num?)?.toInt())
        .whereType<int>()
        .toList();
  }

  /// Returns orders with the customer name and total paid amount.
  ///
  /// [status] limits the result to one status (null means every status) and
  /// [query] searches the customer's name.
  Future<List<Order>> getOrders({String? status, String query = ''}) async {
    final Database db = await database;
    final List<String> conditions = <String>[];
    final List<Object?> args = <Object?>[];

    if (status != null && status.isNotEmpty) {
      conditions.add('o.status = ?');
      args.add(status);
    }

    final String term = query.trim();
    if (term.isNotEmpty) {
      conditions.add('c.name LIKE ?');
      args.add('%$term%');
    }

    final String where = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT o.*, c.name AS customer_name, c.phone AS customer_phone,
             COALESCE(SUM(p.amount), 0) AS paid_amount,
             (SELECT COUNT(*) FROM $_orderPhotosTable ph
              WHERE ph.order_id = o.id) AS photo_count
      FROM $_ordersTable o
      JOIN $_customersTable c ON c.id = o.customer_id
      LEFT JOIN $_paymentsTable p ON p.order_id = o.id
      $where
      GROUP BY o.id
      ORDER BY o.delivery_date ASC, o.id DESC
    ''', args);

    return rows.map(Order.fromMap).toList();
  }

  /// Returns one order by [id], or null when it does not exist.
  Future<Order?> getOrderById(int id) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      '''
      SELECT o.*, c.name AS customer_name, c.phone AS customer_phone,
             COALESCE(SUM(p.amount), 0) AS paid_amount,
             (SELECT COUNT(*) FROM $_orderPhotosTable ph
              WHERE ph.order_id = o.id) AS photo_count
      FROM $_ordersTable o
      JOIN $_customersTable c ON c.id = o.customer_id
      LEFT JOIN $_paymentsTable p ON p.order_id = o.id
      WHERE o.id = ?
      GROUP BY o.id
      LIMIT 1
      ''',
      <Object?>[id],
    );
    return rows.isEmpty ? null : Order.fromMap(rows.first);
  }

  /// Returns every order of one customer, newest delivery date first.
  Future<List<Order>> getOrdersByCustomer(int customerId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      '''
      SELECT o.*, c.name AS customer_name, c.phone AS customer_phone,
             COALESCE(SUM(p.amount), 0) AS paid_amount,
             (SELECT COUNT(*) FROM $_orderPhotosTable ph
              WHERE ph.order_id = o.id) AS photo_count
      FROM $_ordersTable o
      JOIN $_customersTable c ON c.id = o.customer_id
      LEFT JOIN $_paymentsTable p ON p.order_id = o.id
      WHERE o.customer_id = ?
      GROUP BY o.id
      ORDER BY o.delivery_date DESC, o.id DESC
      ''',
      <Object?>[customerId],
    );
    return rows.map(Order.fromMap).toList();
  }

  /// Returns the sum of the remaining balances of all orders of a customer.
  Future<double> getCustomerBalance(int customerId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(o.price - COALESCE(p.paid, 0)), 0) AS balance
      FROM $_ordersTable o
      LEFT JOIN (
        SELECT order_id, SUM(amount) AS paid
        FROM $_paymentsTable
        GROUP BY order_id
      ) p ON p.order_id = o.id
      WHERE o.customer_id = ?
      ''',
      <Object?>[customerId],
    );
    return _asDouble(rows.first['balance']) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Payments (khata)
  // ---------------------------------------------------------------------------

  /// Records a payment for an order and returns its id.
  Future<int> addPayment(Payment payment) async {
    final Database db = await database;
    final int id = await db.insert(_paymentsTable, payment.toMap());
    _afterWrite();
    return id;
  }

  /// Updates one payment (amount, date and note).
  Future<int> updatePayment(Payment payment) async {
    final Database db = await database;
    final int? id = payment.id;
    if (id == null) return 0;
    final int updated = await db.update(
      _paymentsTable,
      payment.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return updated;
  }

  /// Marks an order delivered and stamps the delivery time.
  Future<int> setOrderDelivered(int id) async {
    final Database db = await database;
    final int updated = await db.update(
      _ordersTable,
      <String, Object?>{
        'status': OrderStatus.delivered,
        'status_changed_at': DateTime.now().toIso8601String(),
        'delivered_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return updated;
  }

  /// Deletes the payment with [id].
  Future<int> deletePayment(int id) async {
    final Database db = await database;
    final int deleted = await db.delete(
      _paymentsTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    _afterWrite();
    return deleted;
  }

  /// Every payment, used by the dashboard month totals.
  Future<List<Payment>> getAllPayments() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _paymentsTable,
      orderBy: 'paid_on DESC, id DESC',
    );
    return rows.map(Payment.fromMap).toList();
  }

  /// Returns all payments of one order, newest first.
  Future<List<Payment>> getPaymentsByOrder(int orderId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      _paymentsTable,
      where: 'order_id = ?',
      whereArgs: <Object?>[orderId],
      orderBy: 'paid_on DESC, id DESC',
    );
    return rows.map(Payment.fromMap).toList();
  }

  /// SQLite may return either an int or a double for a REAL column.
  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
