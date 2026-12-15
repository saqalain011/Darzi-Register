import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/models/measurement_catalog.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/measurement_slip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Customer customer = Customer(
    name: 'Hanif',
    phone: '03001234567',
    customerNo: 12,
    createdAt: DateTime(2025, 1, 1),
  );

  Widget harness(Widget child, {Locale locale = const Locale('en')}) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[child],
          ),
        ),
      ),
    );
  }

  MeasurementSet filledSet(String garment, {double value = 38.5}) {
    final Map<String, double> values = <String, double>{};
    final Map<String, Object?> styles = <String, Object?>{};
    for (final MeasurementFieldDef field in MeasurementCatalog.forGarment(
      garment,
    )) {
      switch (field.type) {
        case MeasurementFieldType.inches:
        case MeasurementFieldType.count:
          values[field.key] = value;
        case MeasurementFieldType.choice:
          if (field.choices.isNotEmpty) {
            styles[field.key] = field.choices.first.code;
          }
        case MeasurementFieldType.flag:
          styles[field.key] = true;
        case MeasurementFieldType.text:
          styles[field.key] =
              'Extra stitching and finishing note for this garment, '
              'including pocket details, lining and careful pressing.';
      }
    }
    return MeasurementSet(
      customerId: 1,
      garmentType: garment,
      measuredOn: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 1),
      values: values,
      styles: styles,
      notes: 'Extra stitching notes',
    );
  }

  testWidgets(
    'small slip uses fixed width, light palette and one fraction span',
    (WidgetTester tester) async {
      final MeasurementFieldDef qameezChoice = MeasurementCatalog.qameezFields
          .firstWhere(
            (MeasurementFieldDef field) =>
                field.type == MeasurementFieldType.choice &&
                field.choices.isNotEmpty,
          );
      final MeasurementSet qameez = MeasurementSet(
        customerId: 1,
        garmentType: MeasurementGarment.qameez,
        measuredOn: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
        values: <String, double>{
          'length': 18.5,
          'sleeve': 18.25,
          'chest': 18.75,
        },
        styles: <String, Object?>{
          qameezChoice.key: qameezChoice.choices.first.code,
        },
      );

      final Widget slip = MeasurementSlip(
        customer: customer,
        sets: <MeasurementSet>[qameez],
        shopName: 'My Shop',
        shopMobile: '03009876543',
        date: DateTime(2025, 1, 2),
        customerNumber: 12,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[slip],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(MeasurementSlip)).width, 360);
      expect(
        tester.widget<Container>(find.byType(Container).first).color,
        const Color(0xFFFFFFFF),
      );
      expect(find.text('My Shop'), findsOneWidget);
      expect(find.text('0300-9876543'), findsOneWidget);
      expect(find.text('Hanif'), findsOneWidget);
      expect(find.text('Customer #12'), findsOneWidget);
      expect(find.text('QAMEEZ'), findsOneWidget);
      expect(find.text('Length'), findsOneWidget);
      expect(find.text('Darzi Register'), findsOneWidget);
      expect(find.text('Measurement slip'), findsNothing);
      expect(find.text('Embroidery'), findsNothing);

      for (final String fraction in <String>['1/4', '1/2', '3/4']) {
        expect(
          find.byWidgetPredicate(
            (Widget widget) =>
                widget is RichText &&
                widget.text.toPlainText().endsWith(fraction),
          ),
          findsWidgets,
          reason: 'fraction $fraction must be rendered as a text span',
        );
      }

      final TextSpan span =
          tester
                  .widget<RichText>(
                    find.byWidgetPredicate(
                      (Widget widget) =>
                          widget is RichText &&
                          widget.text.toPlainText() == '18\u20091/2',
                    ),
                  )
                  .text
              as TextSpan;
      final TextSpan realSpan = span.children!.first as TextSpan;
      expect(
        realSpan.children!.map((InlineSpan s) => s.toPlainText()),
        <String>['18', '\u2009', '1/2'],
      );
      final TextSpan fractionSpan = realSpan.children!.last as TextSpan;
      expect(fractionSpan.style?.fontSize, 16 * 0.6);
      expect(fractionSpan.style?.fontWeight, FontWeight.w700);
    },
  );

  testWidgets('few fields fit in one image', (WidgetTester tester) async {
    final GlobalKey full = GlobalKey();
    final GlobalKey first = GlobalKey();
    final GlobalKey second = GlobalKey();
    await tester.pumpWidget(
      harness(
        MeasurementSlipPack(
          customer: customer,
          sets: <MeasurementSet>[
            MeasurementSet(
              customerId: 1,
              garmentType: MeasurementGarment.qameez,
              measuredOn: DateTime(2025, 1, 1),
              updatedAt: DateTime(2025, 1, 1),
              values: <String, double>{'length': 38},
            ),
          ],
          shopName: 'My Shop',
          shopMobile: '03009876543',
          date: DateTime(2025, 1, 2),
          fullKey: full,
          firstKey: first,
          secondKey: second,
        ),
      ),
    );

    final Size size = tester.getSize(find.byKey(full));
    expect(size.width, MeasurementSlip.slipWidth);
    expect(size.height, lessThanOrEqualTo(MeasurementSlip.maxImageHeight));
  });

  testWidgets('full slip splits into two labelled images', (
    WidgetTester tester,
  ) async {
    addTearDown(() {
      tester.view.platformDispatcher.clearTextScaleFactorTestValue();
    });
    tester.view.platformDispatcher.textScaleFactorTestValue = 1.5;
    final GlobalKey full = GlobalKey();
    final GlobalKey first = GlobalKey();
    final GlobalKey second = GlobalKey();
    await tester.pumpWidget(
      harness(
        MeasurementSlipPack(
          customer: customer,
          sets: <MeasurementSet>[
            filledSet(MeasurementGarment.qameez),
            filledSet(MeasurementGarment.shalwar),
            filledSet(MeasurementGarment.suit),
          ],
          shopName: 'My Shop',
          shopMobile: '03009876543',
          date: DateTime(2025, 1, 2),
          fullKey: full,
          firstKey: first,
          secondKey: second,
        ),
      ),
    );

    final double fullHeight = tester.getSize(find.byKey(full)).height;
    expect(fullHeight, greaterThan(MeasurementSlip.maxImageHeight));

    for (final GlobalKey key in <GlobalKey>[first, second]) {
      final Size size = tester.getSize(find.byKey(key));
      expect(size.width, MeasurementSlip.slipWidth);
      expect(size.height, lessThanOrEqualTo(MeasurementSlip.maxImageHeight));
    }
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('Hanif'), findsNWidgets(3));
  });

  testWidgets('Urdu slip mirrors direction and keeps western digits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(
        MeasurementSlip(
          customer: customer,
          sets: <MeasurementSet>[
            filledSet(MeasurementGarment.qameez, value: 18.5),
          ],
          shopName: 'پہننے کی دکان',
          shopMobile: '03009876543',
          date: DateTime(2025, 1, 2),
          customerNumber: 12,
        ),
        locale: const Locale('ur'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(MeasurementSlip))),
      TextDirection.rtl,
    );
    expect(find.text('گراہک #12'), findsOneWidget);
    expect(find.text('18\u20091/2'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is RichText && widget.text.toPlainText() == '18\u20091/2',
      ),
      findsWidgets,
    );
  });
}
