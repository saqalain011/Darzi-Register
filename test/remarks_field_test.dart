import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/widgets/remarks_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TextEditingController controller) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Form(
        child: RemarksField(label: 'Remarks', controller: controller),
      ),
    ),
  );
}

void main() {
  testWidgets('inserts a space before a fraction after a digit', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController(text: '38');
    await tester.pumpWidget(_harness(controller));

    expect(find.text('1/2'), findsNothing);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1/2'));
    await tester.pumpAndSettle();

    expect(controller.text, '38 1/2');
    expect(controller.selection.baseOffset, 6);
    expect(FocusManager.instance.primaryFocus?.hasFocus, isTrue);
  });

  testWidgets('inserts in the middle without replacing existing text', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController(
      text: 'abc 12 def',
    );
    controller.selection = const TextSelection.collapsed(offset: 6);
    await tester.pumpWidget(_harness(controller));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    // Tapping the field moved the cursor; restore the requested position.
    controller.selection = const TextSelection.collapsed(offset: 6);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3/4'));
    await tester.pumpAndSettle();

    expect(controller.text, 'abc 12 3/4 def');
    expect(controller.selection.baseOffset, 10);
  });

  testWidgets('chips hide again when the field loses focus', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    await tester.pumpWidget(_harness(controller));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsNothing);
  });
}
