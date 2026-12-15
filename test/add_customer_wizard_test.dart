import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/widgets/app_card.dart';
import 'package:darzi_register/widgets/count_stepper.dart';
import 'package:darzi_register/widgets/input_checkbox.dart';
import 'package:darzi_register/widgets/measurement_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wizard({
  Customer? customer,
  Locale locale = const Locale('en'),
  Key? key,
}) {
  return MaterialApp(
    key: key,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: AddCustomerScreen(
      customer: customer,
      nextNumber: 1,
      usedNumbers: <int, String>{},
    ),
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

  testWidgets('name and phone keep normal text selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wizard());

    final Finder nameField = find.byType(TextFormField).first;
    final Finder phoneField = find.byType(TextFormField).at(1);
    final TextField name = tester.widget<TextField>(
      find.descendant(of: nameField, matching: find.byType(TextField)),
    );
    final TextField phone = tester.widget<TextField>(
      find.descendant(of: phoneField, matching: find.byType(TextField)),
    );

    // Neither field disables interactive selection, so any handle they show
    // is Android's platform insertion handle, not our field decoration.
    expect(name.enableInteractiveSelection, isNot(false));
    expect(phone.enableInteractiveSelection, isNot(false));
  });

  Finder connectorFillFinder(int index) {
    final Finder ancestor = find.byKey(
      ValueKey<String>('progress_connector_${index}_fill'),
    );
    final Finder decorated = find.descendant(
      of: ancestor,
      matching: find.byType(DecoratedBox),
    );
    if (decorated.evaluate().isNotEmpty) return decorated;
    return find.descendant(of: ancestor, matching: find.byType(ColoredBox));
  }

  Color connectorColor(Finder finder, WidgetTester tester) {
    final Widget box = tester.element(finder).widget;
    if (box is DecoratedBox) {
      return (box.decoration as BoxDecoration).color ?? Colors.transparent;
    }
    if (box is ColoredBox) return box.color;
    throw StateError('Expected a coloured box, got $box');
  }

  testWidgets('step connectors fill after Next and reset when going back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wizard());
    await tester.pumpAndSettle();

    for (int index = 0; index < 2; index++) {
      final Finder fill = connectorFillFinder(index);
      expect(
        tester.getSize(fill).width,
        0,
        reason: 'connector $index starts grey',
      );
      expect(connectorColor(fill, tester), Colors.transparent);

      final Finder base = find.descendant(
        of: find.byKey(ValueKey<String>('progress_connector_${index}_base')),
        matching: find.byType(ColoredBox),
      );
      final ColorScheme colors = Theme.of(
        tester.element(
          find.byKey(ValueKey<String>('progress_connector_${index}_base')),
        ),
      ).colorScheme;
      expect(connectorColor(base, tester), colors.outlineVariant);
    }

    await tester.enterText(find.byType(TextFormField).first, 'Hanif');
    await tester.tap(find.byType(InputCheckbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    final ColorScheme colors = Theme.of(
      tester.element(
        find.byKey(const ValueKey<String>('progress_connector_0_fill')),
      ),
    ).colorScheme;
    expect(tester.getSize(connectorFillFinder(0)).width, greaterThan(0));
    expect(connectorColor(connectorFillFinder(0), tester), colors.primary);
    expect(tester.getSize(connectorFillFinder(1)).width, 0);

    final Finder previous = find.text('Previous', skipOffstage: false);
    await tester.ensureVisible(previous);
    await tester.pumpAndSettle();
    await tester.tap(previous);
    await tester.pumpAndSettle();

    for (int index = 0; index < 2; index++) {
      expect(
        tester.getSize(connectorFillFinder(index)).width,
        0,
        reason: 'connector $index returns to grey after going back',
      );
    }
  });

  Future<void> goToMeasurement(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).first, 'Hanif');
    await tester.tap(find.byType(InputCheckbox).first);
    await tester.pumpAndSettle();
    final Finder next = find.byType(FilledButton).first;
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
  }

  testWidgets('connectors mirror in Urdu RTL', (WidgetTester tester) async {
    await tester.pumpWidget(_wizard());
    await tester.pumpAndSettle();
    Positioned english = tester.widget<Positioned>(
      find.byKey(const ValueKey<String>('progress_connector_0')),
    );
    expect(english.left, isNotNull);
    expect(english.right, isNull);

    await tester.pumpWidget(
      _wizard(locale: const Locale('ur'), key: UniqueKey()),
    );
    await tester.pumpAndSettle();
    Positioned urdu = tester.widget<Positioned>(
      find.byKey(const ValueKey<String>('progress_connector_0')),
    );
    expect(urdu.right, isNotNull);
    expect(urdu.left, isNull);
  });

  testWidgets('measurement cards align with the date field', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wizard());
    await goToMeasurement(tester);

    final Rect dateRect = tester.getRect(
      find.ancestor(
        of: find.text('Measurement date'),
        matching: find.byType(InputDecorator),
      ),
    );
    final Finder cards = find.byType(AppCard);
    expect(cards, findsNWidgets(3));

    for (int index = 0; index < 3; index++) {
      final Rect cardRect = tester.getRect(cards.at(index));
      expect(cardRect.left, closeTo(dateRect.left, 0.5));
      expect(cardRect.right, closeTo(dateRect.right, 0.5));

      final AppCard card = tester.widget<AppCard>(cards.at(index));
      expect(card.horizontalMargin, 0);
      expect(card.padding, const EdgeInsetsDirectional.symmetric(vertical: 12));
    }
  });

  testWidgets(
    'measurement step fits narrow and wide screens at 1.5x text scale',
    (WidgetTester tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });
      for (final double width in <double>[320, 412]) {
        for (final Locale locale in <Locale>[
          const Locale('en'),
          const Locale('ur'),
        ]) {
          await tester.binding.setSurfaceSize(Size(width, 800));
          tester.view.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(() {
            tester.view.platformDispatcher.clearTextScaleFactorTestValue();
          });

          await tester.pumpWidget(_wizard(locale: locale, key: UniqueKey()));
          await goToMeasurement(tester);

          expect(
            find.byType(AppCard),
            findsNWidgets(3),
            reason: '$width ${locale.languageCode} cards render',
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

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
