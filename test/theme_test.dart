import 'package:darzi_register/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light theme uses the white-and-grey-blue palette', () {
    final ThemeData theme = AppTheme.light;
    final ColorScheme colors = theme.colorScheme;

    expect(colors.surface, AppTheme.white);
    expect(theme.scaffoldBackgroundColor, AppTheme.white);
    expect(colors.surfaceContainerLow, AppTheme.card);
    expect(theme.appBarTheme.backgroundColor, AppTheme.white);
    expect(theme.cardTheme.color, AppTheme.card);
    expect(theme.dialogTheme.backgroundColor, AppTheme.white);
    expect(theme.bottomSheetTheme.backgroundColor, AppTheme.white);
    expect(theme.popupMenuTheme.color, AppTheme.white);
    expect(
      theme.inputDecorationTheme.enabledBorder?.borderSide.color,
      AppTheme.fieldBorder,
    );
    expect(theme.inputDecorationTheme.fillColor, AppTheme.white);
    expect(theme.colorScheme.onSurface, AppTheme.ink);
    expect(theme.colorScheme.onSurfaceVariant, AppTheme.muted);
  });

  test('dark theme keeps its dark palette', () {
    final ThemeData theme = AppTheme.dark;
    expect(theme.colorScheme.surface, const Color(0xFF111827));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF111827));
  });
}
