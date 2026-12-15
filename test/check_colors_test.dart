import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('checked checkbox uses white tick on blue in light theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: Checkbox(value: true, onChanged: _noop)),
      ),
    );

    final CheckboxThemeData checkbox = CheckboxTheme.of(
      tester.element(find.byType(Checkbox)),
    );
    const Set<WidgetState> selected = <WidgetState>{WidgetState.selected};

    expect(checkbox.checkColor?.resolve(selected), AppTheme.white);
    expect(checkbox.fillColor?.resolve(selected), AppTheme.blue);
    expect(checkbox.fillColor?.resolve(<WidgetState>{}), AppTheme.white);
    expect(checkbox.side?.color, AppTheme.uncheckedBoxBorder);
    expect(checkbox.side?.width, 1.5);
  });

  testWidgets('checked checkbox keeps a white tick in dark theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: Checkbox(value: true, onChanged: _noop)),
      ),
    );

    final CheckboxThemeData checkbox = CheckboxTheme.of(
      tester.element(find.byType(Checkbox)),
    );
    const Set<WidgetState> selected = <WidgetState>{WidgetState.selected};

    expect(checkbox.checkColor?.resolve(selected), Colors.white);
    expect(checkbox.fillColor?.resolve(selected), AppTheme.lightBlue);
    expect(checkbox.side?.color, AppTheme.softBorderDark);
  });
}

void _noop(bool? _) {}
