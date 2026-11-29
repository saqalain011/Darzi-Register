import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/widgets/count_stepper.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/measurement_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(Widget child, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Directionality(
        textDirection: direction,
        child: Form(child: child),
      ),
    ),
  );
}

bool _isCircularShape(Widget widget) {
  if (widget is CircleAvatar || widget is ClipOval || widget is CircleBorder) {
    return true;
  }
  if (widget is Container && widget.decoration is BoxDecoration) {
    final BoxDecoration decoration = widget.decoration! as BoxDecoration;
    return decoration.shape == BoxShape.circle;
  }
  return false;
}

Future<void> _unfocus(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

String _plain(WidgetTester tester) {
  final Finder rich = find.descendant(
    of: find.byType(MeasurementValueText),
    matching: find.byType(RichText),
  );
  return tester.widget<RichText>(rich).text.toPlainText();
}

void main() {
  testWidgets('38 plus 1/2 shows 38<thin-space>1/2 and stores 38.5', (
    WidgetTester tester,
  ) async {
    double? captured;
    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          label: 'Length',
          initialValue: 38,
          onChanged: (double? value) => captured = value,
        ),
      ),
    );

    expect(_plain(tester), '38');
    // The field stays mounted, but is hidden until focus.
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget); // chip only

    await tester.tap(find.text('1/2'));
    await tester.pumpAndSettle();
    expect(captured, 38.5);

    // Focused view: thin space + smaller fraction, no glued text.
    final Finder fieldRow = find.ancestor(
      of: find.byType(TextField),
      matching: find.byType(Row),
    );
    final RichText rich = tester
        .widgetList<RichText>(
          find.descendant(of: fieldRow, matching: find.byType(RichText)),
        )
        .singleWhere(
          (RichText item) => item.text.toPlainText().contains('1/2'),
        );
    final TextSpan root = rich.text as TextSpan;
    expect(rich.text.toPlainText(), '\u20091/2');
    expect(root.children, isNotNull);

    await _unfocus(tester);
    expect(_plain(tester), '38\u20091/2');
  });

  testWidgets('typing more digits after choosing a fraction keeps it', (
    WidgetTester tester,
  ) async {
    double? captured;
    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          label: 'Length',
          initialValue: 38,
          onChanged: (double? value) => captured = value,
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1/2'));
    await tester.pumpAndSettle();
    expect(captured, 38.5);

    await tester.enterText(find.byType(TextField), '15');
    await tester.pumpAndSettle();
    expect(captured, 15.5);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '15',
    );

    await _unfocus(tester);
    expect(_plain(tester), '15\u20091/2');
  });

  testWidgets('field accepts whole digits only', (WidgetTester tester) async {
    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          key: const ValueKey<String>('digits'),
          label: 'Length',
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12.5x');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '125',
    );
  });

  testWidgets('tapping the selected chip again clears it', (
    WidgetTester tester,
  ) async {
    double? captured = 38.5;
    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          key: const ValueKey<String>('toggle'),
          label: 'Length',
          initialValue: 38.5,
          onChanged: (double? value) => captured = value,
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1/2'));
    await tester.pumpAndSettle();
    expect(captured, 38);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(captured, isNull);
  });

  testWidgets('saved values split correctly into whole and fraction', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          key: const ValueKey<double>(38.5),
          label: 'Length',
          initialValue: 38.5,
        ),
      ),
    );
    expect(_plain(tester), '38\u20091/2');
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '38',
    );

    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          key: const ValueKey<double>(0.75),
          label: 'Length',
          initialValue: 0.75,
        ),
      ),
    );
    expect(_plain(tester), '\u20093/4');
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );

    await tester.pumpWidget(
      _harness(
        MeasurementInput(
          key: const ValueKey<int>(12),
          label: 'Length',
          initialValue: 12,
        ),
      ),
    );
    expect(_plain(tester), '12');
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '12',
    );
  });

  testWidgets('chips appear only while focused', (WidgetTester tester) async {
    await tester.pumpWidget(
      _harness(
        MeasurementInput(key: const ValueKey<String>('chips'), label: 'Length'),
      ),
    );
    expect(find.text('1/4'), findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);

    await _unfocus(tester);
    expect(find.text('1/4'), findsNothing);
  });

  testWidgets('field respects RTL direction in an Urdu form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        MeasurementInput(label: 'Length', initialValue: 38.5),
        direction: TextDirection.rtl,
      ),
    );

    expect(_plain(tester), '38\u20091/2');
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(TextField))),
      TextDirection.rtl,
    );
  });

  testWidgets('empty focused field stays empty and is start-aligned', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        MeasurementInput(key: const ValueKey<String>('empty'), label: 'Length'),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).textAlign,
      TextAlign.start,
    );
    expect(find.text('0'), findsNothing);
  });

  testWidgets(
    'every focused measurement field has one editable widget and no circle',
    (WidgetTester tester) async {
      const List<String> labels = <String>[
        'Length',
        'Shoulder',
        'Sleeve',
        'Armhole',
        'Width',
        'Chest',
        'Front pocket size',
        'Slit',
        'Collar size',
        'Cuff size',
      ];

      await tester.pumpWidget(
        _harness(
          SingleChildScrollView(
            child: Column(
              children: <Widget>[
                for (final String label in labels)
                  MeasurementInput(key: ValueKey<String>(label), label: label),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ThemeData theme = Theme.of(
        tester.element(find.byType(TextField).first),
      );
      expect(theme.textSelectionTheme.selectionHandleColor, Colors.transparent);

      for (final String label in labels) {
        final Finder field = find.byWidgetPredicate(
          (Widget widget) =>
              widget is InputDecorator && widget.decoration.labelText == label,
        );
        await tester.ensureVisible(field);
        await tester.tap(field);
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: field, matching: find.byType(EditableText)),
          findsOneWidget,
          reason: '$label must contain exactly one editable widget',
        );
        expect(
          tester
              .widget<TextField>(
                find.descendant(of: field, matching: find.byType(TextField)),
              )
              .enableInteractiveSelection,
          isFalse,
          reason: '$label must not show selection handles',
        );
        expect(
          find.descendant(
            of: field,
            matching: find.byWidgetPredicate(_isCircularShape),
          ),
          findsNothing,
          reason: '$label must not contain a circular widget',
        );
      }
    },
  );

  testWidgets('pocket counters still provide the -/+ buttons', (
    WidgetTester tester,
  ) async {
    int captured = 1;
    await tester.pumpWidget(
      _harness(
        CountStepper(
          label: 'Quantity',
          value: 1,
          min: 0,
          max: 2,
          onChanged: (int value) => captured = value,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(captured, 2);
  });
}
