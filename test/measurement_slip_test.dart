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
    createdAt: DateTime(2025, 1, 1),
  );

  Widget harness(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  MeasurementSet filledSet(String garment) {
    final Map<String, double> values = <String, double>{};
    final Map<String, Object?> styles = <String, Object?>{};
    for (final MeasurementFieldDef field in MeasurementCatalog.forGarment(
      garment,
    )) {
      switch (field.type) {
        case MeasurementFieldType.inches:
        case MeasurementFieldType.count:
          values[field.key] = 38.5;
        case MeasurementFieldType.choice:
          if (field.choices.isNotEmpty) {
            styles[field.key] = field.choices.first.code;
          }
        case MeasurementFieldType.flag:
          styles[field.key] = true;
        case MeasurementFieldType.text:
          styles[field.key] = 'sample';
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

  testWidgets('small slip shows shop, customer and bold fractions', (
    WidgetTester tester,
  ) async {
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
      values: <String, double>{'length': 38.5},
      styles: <String, Object?>{
        qameezChoice.key: qameezChoice.choices.first.code,
      },
    );

    await tester.pumpWidget(
      harness(
        MeasurementSlip(
          customer: customer,
          sets: <MeasurementSet>[qameez],
          shopName: 'My Shop',
          shopMobile: '03009876543',
          date: DateTime(2025, 1, 2),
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
    expect(find.text(qameezChoice.choices.first.labelEn), findsOneWidget);
    expect(find.text('Darzi Register'), findsOneWidget);
    expect(
      find.text('Embroidery'),
      findsNothing,
      reason: 'unticked checkbox features are hidden',
    );

    final TextSpan span =
        tester
                .widget<RichText>(
                  find.byWidgetPredicate(
                    (Widget widget) =>
                        widget is RichText &&
                        widget.text.toPlainText() == '38\u20091/2',
                  ),
                )
                .text
            as TextSpan;
    final TextSpan realSpan = span.children!.first as TextSpan;
    expect(realSpan.children!.map((InlineSpan s) => s.toPlainText()), <String>[
      '38',
      '\u2009',
      '1/2',
    ]);
    expect(
      (realSpan.children!.first as TextSpan).style?.fontWeight,
      FontWeight.w700,
    );
  });

  testWidgets('full slip fits in one image when it has few fields', (
    WidgetTester tester,
  ) async {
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

  testWidgets('a full slip splits into two compact images when too tall', (
    WidgetTester tester,
  ) async {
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
      expect(
        size.height / size.width,
        lessThanOrEqualTo(1.5),
        reason: 'each shared image stays within the 1.5 ratio',
      );
    }

    // The full page and the first split page use the full header; the second
    // page uses the compact repeated header instead.
    expect(find.text('Measurement slip'), findsNWidgets(2));
    expect(find.text('Hanif'), findsNWidgets(3));
  });
}
