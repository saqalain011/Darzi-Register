import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final dynamic db = await DatabaseHelper.instance.database;
    await db.delete('payments');
    await db.delete('orders');
    await db.delete('measurement_sets');
    await db.delete('customers');
  });

  test('fraction and counter are saved and reloaded', () async {
    final int id = await DatabaseHelper.instance.saveCustomerBundle(
      customer: Customer(
        name: 'Hanif',
        phone: '03421234567',
        createdAt: DateTime(2025, 1, 1),
      ),
      measurements: <MeasurementSet>[
        MeasurementSet(
          customerId: 0,
          garmentType: MeasurementGarment.qameez,
          measuredOn: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          values: <String, double>{'length': 38.5, 'frontPocketCount': 2},
        ),
      ],
    );

    final Customer? customer = await DatabaseHelper.instance.getCustomer(id);
    expect(customer?.name, 'Hanif');

    final List<MeasurementSet> sets = await DatabaseHelper.instance
        .getMeasurementSets(id);
    final MeasurementSet qameez = sets.singleWhere(
      (MeasurementSet set) => set.garmentType == MeasurementGarment.qameez,
    );
    expect(qameez.values['length'], 38.5);
    expect(qameez.values['frontPocketCount'], 2);
  });

  test('dropdown choices and flags survive a save/load round trip', () async {
    final Customer customer = Customer(
      name: 'Style test',
      phone: '0300',
      createdAt: DateTime(2025, 1, 1),
    );
    final int id = await DatabaseHelper.instance.saveCustomerBundle(
      customer: customer,
      measurements: <MeasurementSet>[
        MeasurementSet(
          customerId: 0,
          garmentType: MeasurementGarment.qameez,
          measuredOn: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          values: <String, double>{'collarSize': 15.5},
          styles: <String, Object?>{'collarType': 'ban'},
        ),
        MeasurementSet(
          customerId: 0,
          garmentType: MeasurementGarment.suit,
          measuredOn: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          styles: <String, Object?>{'doublePatti': true},
        ),
      ],
    );

    final List<MeasurementSet> loaded = await DatabaseHelper.instance
        .getMeasurementSets(id);
    final MeasurementSet qameez = loaded.singleWhere(
      (MeasurementSet set) => set.garmentType == MeasurementGarment.qameez,
    );
    final MeasurementSet suit = loaded.singleWhere(
      (MeasurementSet set) => set.garmentType == MeasurementGarment.suit,
    );
    expect(qameez.values['collarSize'], 15.5);
    expect(qameez.styles['collarType'], 'ban');
    expect(suit.styles['doublePatti'], true);
  });

  test('editing reloads the saved customer and its measurement sets', () async {
    final int id = await DatabaseHelper.instance.saveCustomerBundle(
      customer: Customer(
        name: 'Edit me',
        phone: '0301',
        createdAt: DateTime(2025, 1, 1),
      ),
      measurements: <MeasurementSet>[
        MeasurementSet(
          customerId: 0,
          garmentType: MeasurementGarment.qameez,
          measuredOn: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          values: <String, double>{'length': 38.5, 'frontPocketCount': 3},
          styles: <String, Object?>{'collarType': 'ban'},
        ),
      ],
    );

    // This is exactly what AddCustomerScreen does in edit mode.
    final Customer? customer = await DatabaseHelper.instance.getCustomer(id);
    final List<MeasurementSet> sets = await DatabaseHelper.instance
        .getMeasurementSets(id);

    expect(customer?.name, 'Edit me');
    expect(sets.single.values['length'], 38.5);
    expect(sets.single.values['frontPocketCount'], 3);
    expect(sets.single.styles['collarType'], 'ban');
  });
}
