import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/widgets/count_stepper.dart';
import 'package:darzi_register/widgets/input_checkbox.dart';
import 'package:darzi_register/widgets/measurement_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wizard({Customer? customer}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: AddCustomerScreen(customer: customer),
  );
}

void main() {
  testWidgets('step 1 requires both name and phone', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wizard());

    expect(find.text('Add Customer'), findsOneWidget);
    expect(
      find.text('Enter the customer\'s basic information'),
      findsOneWidget,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Mobile number is required'), findsOneWidget);
    // Still on the first step.
    expect(find.text('Measurement date'), findsNothing);
  });

  testWidgets('no-mobile checkbox allows continuing without a phone', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wizard());

    await tester.enterText(find.byType(TextFormField).first, 'Hanif');
    await tester.tap(find.byType(InputCheckbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 2 from reference/mesurement.jpeg is visible.
    expect(find.text('Measurement date'), findsOneWidget);
    expect(find.text('Qameez', skipOffstage: false), findsOneWidget);

    // The later sections are covered by the catalog order test; here we only
    // need to prove the wizard reached the measurement step.
    expect(find.text('Previous', skipOffstage: false), findsOneWidget);
    expect(find.text('Next', skipOffstage: false), findsOneWidget);

    // The two pocket counters and the measurement inputs are present.
    expect(find.byType(CountStepper, skipOffstage: false), findsNWidgets(2));
    expect(find.byType(MeasurementInput), findsWidgets);
  });

  testWidgets('editing pre-fills the customer details', (
    WidgetTester tester,
  ) async {
    final DateTime created = DateTime(2025, 11, 28);
    await tester.pumpWidget(
      _wizard(
        customer: Customer(
          id: 3,
          name: 'Hanif',
          phone: '03421234567',
          createdAt: created,
        ),
      ),
    );

    final TextFormField nameField = tester.widget<TextFormField>(
      find.byType(TextFormField).at(0),
    );
    final TextFormField phoneField = tester.widget<TextFormField>(
      find.byType(TextFormField).at(1),
    );

    expect(nameField.controller!.text, 'Hanif');
    expect(phoneField.controller!.text, '0342-1234567');
    expect(find.text('Edit Customer'), findsOneWidget);
  });
}
