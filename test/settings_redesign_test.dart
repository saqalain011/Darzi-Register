import 'dart:io';

import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/settings_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/services/shop_profile.dart';
import 'package:darzi_register/services/theme_mode_store.dart';
import 'package:darzi_register/ui/design/app_icons.dart';
import 'package:darzi_register/ui/design/design_tokens.dart';
import 'package:darzi_register/ui/design/settings_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _screen() => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: const SettingsScreen(),
);

Future<void> _pump(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _tapRow(WidgetTester tester, String label) async {
  final Finder row = find.widgetWithText(SettingsRow, label).first;
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    ShopProfileStore.notifier.value = const ShopProfile();
  });

  test('support link uses the single support number constant', () {
    final Uri uri = buildSupportUri('Hi, I need help');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/${DesignTokens.supportNumber}');
    expect(uri.queryParameters['text'], 'Hi, I need help');
  });

  testWidgets('photo sheet removes the photo and keeps the store in sync', (
    WidgetTester tester,
  ) async {
    final File photo = File('${Directory.systemTemp.path}/settings_photo.jpg');
    photo.writeAsBytesSync(<int>[1, 2, 3]);
    await const ShopProfileStore().save(
      ShopProfile(
        shopName: 'My Shop',
        mobile: '03001234567',
        photoPath: photo.path,
      ),
    );

    await tester.pumpWidget(_screen());
    await _pump(tester);

    await tester.tap(find.byIcon(AppIcons.camera).first);
    await tester.pumpAndSettle();
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.text('Remove photo'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    expect(ShopProfileStore.notifier.value.photoPath, isEmpty);
    expect(photo.existsSync(), isFalse);
  });

  testWidgets('theme sheet applies the chosen mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_screen());
    await _pump(tester);
    await _tapRow(tester, 'Theme');
    expect(find.text('System'), findsWidgets);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsWidgets);
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(ThemeModeController.notifier.value, ThemeMode.dark);
  });

  testWidgets('trailing sits at the end and title uses the shared style', (
    WidgetTester tester,
  ) async {
    for (final Locale locale in <Locale>[
      const Locale('en'),
      const Locale('ur'),
    ]) {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light,
        AppTheme.dark,
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            home: const SettingsScreen(),
          ),
        );
        await tester.pumpAndSettle();

        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(SettingsScreen)),
        );
        final Finder row = find.byWidgetPredicate(
          (Widget widget) =>
              widget is SettingsRow && widget.title == l10n.languageLabel,
        );
        final Rect rowRect = tester.getRect(row);
        final Finder chevron = find.descendant(
          of: row,
          matching: find.byIcon(AppIcons.chevron(tester.element(row))),
        );
        final Rect chevronRect = tester.getRect(chevron);
        if (Directionality.of(tester.element(row)) == TextDirection.rtl) {
          expect(chevronRect.left, closeTo(rowRect.left + 16, 1));
        } else {
          expect(chevronRect.right, closeTo(rowRect.right - 16, 1));
        }

        final Text title = tester.widget<Text>(find.text(l10n.settingsTitle));
        expect(title.style?.fontSize, 22);
        expect(title.style?.fontWeight, FontWeight.w700);
        expect(
          title.style?.color,
          Theme.of(tester.element(find.text(l10n.settingsTitle)))
              .colorScheme
              .onSurface,
        );
      }
    }
  });

  testWidgets('shop timing sheet offers both time pickers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_screen());
    await _pump(tester);
    await _tapRow(tester, 'Shop timing');
    expect(find.text('Opening time'), findsOneWidget);
    expect(find.text('Closing time'), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('8:00 PM'), findsOneWidget);
  });

  testWidgets('logout asks for confirmation', (WidgetTester tester) async {
    await tester.pumpWidget(_screen());
    await _pump(tester);
    await _tapRow(tester, 'Log out');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Log out').last, findsOneWidget);
  });
}
