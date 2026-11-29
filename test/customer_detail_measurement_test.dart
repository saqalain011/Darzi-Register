import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:darzi_register/screens/customer_detail_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/measurement_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> pumpUntilLoaded(WidgetTester tester) async {
  // Skeletonizer's shimmer never settles, so pump in short steps instead.
  for (int attempt = 0; attempt < 30; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(Skeletonizer).evaluate().isNotEmpty &&
        !tester.widget<Skeletonizer>(find.byType(Skeletonizer)).enabled) {
      return;
    }
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUp(() async {
    final dynamic db = await DatabaseHelper.instance.database;
    await db.delete('payments');
    await db.delete('orders');
    await db.delete('measurement_sets');
    await db.delete('customers');
  });

  Future<Customer> seedCustomer() async {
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
          values: <String, double>{'length': 38.5},
        ),
        MeasurementSet(
          customerId: 0,
          garmentType: MeasurementGarment.suit,
          measuredOn: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          styles: <String, Object?>{
            'doublePatti': true,
            'embroidery': false,
            'chaakPattiButton': false,
          },
        ),
      ],
    );
    return (await DatabaseHelper.instance.getCustomer(id))!;
  }

  Widget harness(Customer customer, {Locale locale = const Locale('en')}) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: CustomerDetailScreen(customer: customer),
    );
  }

  Finder rowWithLabel(String label) {
    return find.byWidgetPredicate(
      (Widget widget) =>
          widget is Row &&
          widget.children.any(
            (Widget child) =>
                child is Expanded &&
                child.child is Text &&
                (child.child as Text).data == label,
          ),
    );
  }

  testWidgets('only ticked feature checkboxes appear, with bold values', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 2000));
    final Customer customer = (await tester.runAsync<Customer>(seedCustomer))!;
    await tester.pumpWidget(harness(customer));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await pumpUntilLoaded(tester);

    expect(find.text('Double placket'), findsOneWidget);
    expect(find.text('Embroidery'), findsNothing);
    expect(find.text('Chaak patti button'), findsNothing);
    expect(find.byIcon(Icons.check_box), findsOneWidget);
    expect(find.byIcon(Icons.check_box_outline_blank), findsNothing);

    final Row row = tester.widget<Row>(rowWithLabel('Length'));
    expect(row.children.first, isA<Expanded>());
    expect((row.children.first as Expanded).child, isA<Text>());
    expect((row.children.last as Flexible).child, isA<MeasurementValueText>());

    final Text name = tester.widget<Text>(find.text('Length'));
    expect(name.style?.fontSize, 14);
    expect(name.style?.fontWeight, FontWeight.w400);

    final Finder valueFinder = find.descendant(
      of: rowWithLabel('Length'),
      matching: find.byType(MeasurementValueText),
    );
    final MeasurementValueText value = tester.widget<MeasurementValueText>(
      valueFinder,
    );
    expect(value.style?.fontSize, 16);
    expect(value.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('fractions stay smaller but keep the bold value weight', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MeasurementValueText(
            value: 38.5,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );

    final RichText rich = tester.widget<RichText>(find.byType(RichText));
    final TextSpan span = rich.text as TextSpan;
    final TextSpan realSpan = span.children!.first as TextSpan;
    final TextSpan whole = realSpan.children!.first as TextSpan;
    final TextSpan fraction = realSpan.children!.last as TextSpan;
    expect(whole.text, '38');
    expect(whole.style?.fontWeight, FontWeight.w700);
    expect(fraction.text, '1/2');
    expect(fraction.style?.fontWeight, FontWeight.w700);
    expect(fraction.style?.fontSize, lessThan(16));
  });

  testWidgets('measurement rows mirror in Urdu', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 2000));
    final Customer customer = (await tester.runAsync<Customer>(seedCustomer))!;
    await tester.pumpWidget(harness(customer, locale: const Locale('ur')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await pumpUntilLoaded(tester);

    expect(
      Directionality.of(tester.element(rowWithLabel('لمبائی'))),
      TextDirection.rtl,
    );
  });
}
