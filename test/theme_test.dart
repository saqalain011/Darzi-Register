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

  test('dark theme uses the full-black AMOLED palette', () {
    final ThemeData theme = AppTheme.dark;
    final ColorScheme colors = theme.colorScheme;
    expect(colors.surface, const Color(0xFF000000));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
    expect(colors.surfaceContainerLow, const Color(0xFF141414));
    expect(colors.onSurface, const Color(0xFFF2F2F2));
    expect(colors.onSurfaceVariant, const Color(0xFF9A9A9A));
    expect(colors.primary, const Color(0xFF6D93E8));
    expect(colors.onPrimary, const Color(0xFF0B1220));
    expect(theme.inputDecorationTheme.fillColor, Colors.transparent);
    expect(
      theme.inputDecorationTheme.enabledBorder?.borderSide.color,
      const Color(0xFF2E2E2E),
    );
    expect(theme.cardTheme.color, const Color(0xFF141414));
    expect(theme.dialogTheme.backgroundColor, const Color(0xFF141414));
    expect(theme.bottomSheetTheme.backgroundColor, const Color(0xFF141414));
    expect(theme.popupMenuTheme.color, const Color(0xFF141414));
    expect(
      theme.appBarTheme.systemOverlayStyle?.statusBarIconBrightness,
      Brightness.light,
    );
  });
}
