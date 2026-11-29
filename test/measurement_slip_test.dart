import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:darzi_register/widgets/measurement_slip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('measurement slip shows shop, customer and filled values', (
    WidgetTester tester,
  ) async {
    final Customer customer = Customer(
      name: 'Hanif',
      phone: '03001234567',
      createdAt: DateTime(2025, 1, 1),
    );
    final MeasurementSet qameez = MeasurementSet(
      customerId: 1,
      garmentType: MeasurementGarment.qameez,
      measuredOn: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 1),
      values: <String, double>{'length': 38.5},
      styles: <String, Object?>{'collarType': 'ban'},
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: MeasurementSlip(
            customer: customer,
            sets: <MeasurementSet>[qameez],
            shopName: 'My Shop',
            shopMobile: '03009876543',
            date: DateTime(2025, 1, 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Shop'), findsOneWidget);
    expect(find.text('0300-9876543'), findsOneWidget);
    expect(find.text('Measurement slip'), findsOneWidget);
    expect(find.text('Hanif'), findsOneWidget);
    expect(find.text('0300-1234567'), findsOneWidget);
    expect(find.text('Qameez'), findsOneWidget);
    expect(find.text('Length'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('38') &&
            widget.text.toPlainText().contains('1/2'),
      ),
      findsOneWidget,
    );
    expect(find.text('Ban'), findsOneWidget);
    expect(find.text('Darzi Register'), findsOneWidget);
  });
}
