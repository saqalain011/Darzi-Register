// ignore_for_file: deprecated_member_use
import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/add_customer_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/app_spacing.dart';
import 'package:darzi_register/widgets/input_checkbox.dart';
import 'package:darzi_register/widgets/measurement_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget wizard({
  ThemeData? theme,
  Locale locale = const Locale('en'),
  Key? key,
}) {
  return MaterialApp(
    key: key,
    theme: theme ?? AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: const AddCustomerScreen(nextNumber: 1, usedNumbers: <int, String>{}),
  );
}

Future<void> tapText(WidgetTester tester, String text) async {
  final Finder finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> goToStep(WidgetTester tester, int step) async {
  for (int index = 0; index < step; index++) {
    final Finder next = find.byType(FilledButton).first;
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
  }
}

/// Tapping Save starts a [LoadingButton] spinner (an infinite animation), so
/// `pumpAndSettle` cannot be used until the wizard route has popped.
Future<void> tapSaveAndWait(WidgetTester tester, String label) async {
  final Finder finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  for (
    int index = 0;
    index < 40 && find.byType(AddCustomerScreen).evaluate().isNotEmpty;
    index++
  ) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Finder fieldWithLabel(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is TextField && widget.decoration?.labelText == label,
);

/// Collects labels from the live semantics tree (bySemanticsLabel relies on
/// renderObject.debugSemantics, which is not populated for every annotation).
bool hasStepSemantics(WidgetTester tester, String label) =>
    semanticsLabels(tester).any((String value) => value.startsWith(label));

Set<String> semanticsLabels(WidgetTester tester) {
  final Set<String> labels = <String>{};
  bool visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren(visit);
    return true;
  }

  final SemanticsNode? root =
      tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return labels;
}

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

  testWidgets('phone field and no-phone checkbox keep the field gap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.pumpAndSettle();

    final Rect phone = tester.getRect(fieldWithLabel('Mobile number'));
    final Rect checkbox = tester.getRect(find.byType(InputCheckbox));
    expect(
      checkbox.top - phone.bottom,
      greaterThanOrEqualTo(AppSpacing.fieldGap - 0.5),
    );
  });

  testWidgets('connector ends exactly on the circle circumferences', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.pumpAndSettle();
    final SemanticsHandle handle = tester.ensureSemantics();

    final List<Rect> circles = <Rect>[
      for (int index = 0; index < 3; index++)
        tester.getRect(
          find.byKey(ValueKey<String>('step_circle_shape_$index')),
        ),
    ];
    expect(circles, hasLength(3));

    for (int index = 0; index < 2; index++) {
      final Rect line = tester.getRect(
        find.byKey(ValueKey<String>('progress_connector_${index}_base')),
      );
      expect(line.left, closeTo(circles[index].right, 0.5));
      expect(line.right, closeTo(circles[index + 1].left, 0.5));
    }
    handle.dispose();
  });

  testWidgets('international and landline numbers pass phone validation', (
    WidgetTester tester,
  ) async {
    for (final String number in <String>['+966501234567', '0943123456']) {
      await tester.pumpWidget(wizard(key: UniqueKey()));
      await tester.pumpAndSettle();
      await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
      await tester.enterText(fieldWithLabel('Mobile number'), number);
      await goToStep(tester, 1);
      expect(find.text('Measurement date'), findsOneWidget);
    }
  });

  testWidgets('only the name field keeps a microphone button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.pumpAndSettle();
    final Finder more = find.text('More details');
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.mic_none), findsOneWidget);
  });

  testWidgets('no-phone checkbox clears and disables the phone field', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.pumpAndSettle();
    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.enterText(fieldWithLabel('Mobile number'), '03421234567');
    await tester.tap(find.byType(InputCheckbox));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(fieldWithLabel('Mobile number'))
          .controller!
          .text,
      isEmpty,
    );
    expect(
      tester.widget<TextField>(fieldWithLabel('Mobile number')).enabled,
      isFalse,
    );
    await tapText(tester, 'Next');
    expect(find.text('Measurement date'), findsOneWidget);
  });

  testWidgets('discard dialog protects unsaved edits', (
    WidgetTester tester,
  ) async {
    // The wizard must be pushed onto a route so the AppBar shows a back button.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddCustomerScreen(
                    nextNumber: 1,
                    usedNumbers: <int, String>{},
                  ),
                ),
              ),
              child: const Text('Open wizard'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open wizard'));
    await tester.pumpAndSettle();
    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tapText(tester, 'Keep editing');
    expect(fieldWithLabel('Customer name'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(fieldWithLabel('Customer name'))
          .controller!
          .text,
      'Hanif',
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText(tester, 'Discard');
    expect(fieldWithLabel('Customer name'), findsNothing);
  });

  testWidgets('step semantics cover completed, current and future', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.pumpAndSettle();
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pump();
    expect(hasStepSemantics(tester, 'Step 1 of 3, Customer, current'), isTrue);
    expect(
      hasStepSemantics(tester, 'Step 2 of 3, Measurement, not completed'),
      isTrue,
    );
    expect(
      hasStepSemantics(tester, 'Step 3 of 3, Order, not completed'),
      isTrue,
    );

    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.tap(find.byType(InputCheckbox));
    await tester.pumpAndSettle();
    await tapText(tester, 'Next');
    await tester.pump();

    expect(
      hasStepSemantics(tester, 'Step 1 of 3, Customer, completed'),
      isTrue,
    );
    expect(
      hasStepSemantics(tester, 'Step 2 of 3, Measurement, current'),
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets('measurement dropdown popup stays small and anchored', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.enterText(fieldWithLabel('Mobile number'), '03421234567');
    await goToStep(tester, 1);

    final Finder shalwar = find.byWidgetPredicate(
      (Widget widget) =>
          widget is InputDecorator && widget.decoration.labelText == 'Shalwar',
    );
    await tester.ensureVisible(shalwar);
    await tester.pumpAndSettle();
    await tester.tap(shalwar);
    await tester.pumpAndSettle();

    final Finder option = find.text('Trouser').last;
    expect(option, findsOneWidget);
    final Rect rect = tester.getRect(option);
    expect(rect.height, lessThan(60));
    expect(rect.width, lessThan(tester.view.physicalSize.width / 2));
    expect(rect.top, greaterThanOrEqualTo(0));
  });

  testWidgets('checkbox tick colours come from the theme in both modes', (
    WidgetTester tester,
  ) async {
    for (final ThemeData theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: InputCheckbox(
              label: 'Checked',
              value: true,
              onChanged: (_) {},
              enabled: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Element element = tester.element(find.byType(InputCheckbox));
      final CheckboxThemeData checkboxTheme = CheckboxTheme.of(element);
      final ColorScheme colors = Theme.of(element).colorScheme;
      expect(
        checkboxTheme.fillColor!.resolve(<WidgetState>{WidgetState.selected}),
        colors.primary,
      );
      expect(
        checkboxTheme.checkColor!.resolve(<WidgetState>{WidgetState.selected}),
        Colors.white,
      );
    }
  });

  testWidgets('save without order writes only the customer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.enterText(fieldWithLabel('Mobile number'), '03421234567');
    await goToStep(tester, 2);
    await tapSaveAndWait(tester, 'Save without order');

    await tester.runAsync(() async {
      final dynamic db = await DatabaseHelper.instance.database;
      expect(await db.query('customers'), hasLength(1));
      expect(await db.query('orders'), isEmpty);
      expect(await db.query('payments'), isEmpty);
    });
  });

  testWidgets('untouched step 3 creates no order on Save', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.enterText(fieldWithLabel('Mobile number'), '03421234567');
    await goToStep(tester, 2);
    await tapSaveAndWait(tester, 'Save');

    await tester.runAsync(() async {
      final dynamic db = await DatabaseHelper.instance.database;
      expect(await db.query('customers'), hasLength(1));
      expect(await db.query('orders'), isEmpty);
    });
  });

  testWidgets('measurement fraction and order advance are saved together', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(wizard());
    await tester.enterText(fieldWithLabel('Customer name'), 'Hanif');
    await tester.enterText(fieldWithLabel('Mobile number'), '03421234567');
    await goToStep(tester, 1);

    final Finder lengthField = fieldWithLabel('Length').first;
    await tester.ensureVisible(lengthField);
    await tester.pumpAndSettle();
    await tester.tap(lengthField);
    await tester.pumpAndSettle();
    await tester.enterText(lengthField, '38');
    await tester.pumpAndSettle();
    await tapText(tester, '1/2');
    await goToStep(tester, 1);

    final Finder garment = find.byWidgetPredicate(
      (Widget widget) =>
          widget is InputDecorator &&
          widget.decoration.labelText == 'Garment type',
    );
    await tester.ensureVisible(garment);
    await tester.pumpAndSettle();
    await tester.tap(garment);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shalwar Kameez').last);
    await tester.pumpAndSettle();

    await tester.enterText(fieldWithLabel('Total amount'), '1200');
    await tester.enterText(fieldWithLabel('Advance paid'), '100');
    await tester.pumpAndSettle();
    await tapSaveAndWait(tester, 'Save');

    await tester.runAsync(() async {
      final dynamic db = await DatabaseHelper.instance.database;
      final List<Map<String, Object?>> customers = await db.query('customers');
      expect(customers, hasLength(1));
      final List<Map<String, Object?>> sets = await db.query(
        'measurement_sets',
      );
      expect(sets, hasLength(1));
      expect(sets.first['values_json'], contains('38.5'));
      final List<Map<String, Object?>> orders = await db.query('orders');
      expect(orders, hasLength(1));
      final List<Map<String, Object?>> payments = await db.query('payments');
      expect(payments, hasLength(1));
      expect(payments.first['amount'], 100.0);
    });
  });

  testWidgets(
    'every step fits light and dark, English and Urdu RTL at 320 and 412',
    (WidgetTester tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
        tester.view.platformDispatcher.clearTextScaleFactorTestValue();
      });
      tester.view.platformDispatcher.textScaleFactorTestValue = 1.3;

      for (final double width in <double>[320, 412]) {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          for (final Locale locale in <Locale>[
            const Locale('en'),
            const Locale('ur'),
          ]) {
            await tester.binding.setSurfaceSize(Size(width, 800));
            await tester.pumpWidget(
              wizard(theme: theme, locale: locale, key: UniqueKey()),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            await tester.enterText(find.byType(TextFormField).first, 'Hanif');
            if (locale.languageCode == 'en') {
              await tester.enterText(
                find.byType(TextFormField).at(1),
                '03421234567',
              );
            } else {
              await tester.tap(find.byType(InputCheckbox));
            }
            await goToStep(tester, 1);
            expect(find.byType(MeasurementInput), findsWidgets);
            expect(tester.takeException(), isNull);

            await goToStep(tester, 1);
            expect(tester.takeException(), isNull);
          }
        }
      }
    },
  );
}
