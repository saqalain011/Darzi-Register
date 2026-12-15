import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/settings_screen.dart';
import 'package:darzi_register/screens/shop_profile_screen.dart';
import 'package:darzi_register/services/locale_store.dart';
import 'package:darzi_register/services/shop_profile.dart';
import 'package:darzi_register/ui/design/settings_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget _screen(Widget home) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

Future<void> _pump(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _scrollDown(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).first, const Offset(0, -500));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppLocale.notifier.value = null;
    final dynamic db = await DatabaseHelper.instance.database;
    await db.delete('payments');
    await db.delete('orders');
    await db.delete('measurement_sets');
    await db.delete('customers');
  });

  testWidgets('shop profile save and load', (WidgetTester tester) async {
    const ShopProfileStore store = ShopProfileStore();
    await tester.pumpWidget(_screen(const ShopProfileScreen(store: store)));
    await _pump(tester);

    final List<TextFormField> fields = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .toList();
    expect(fields, hasLength(4));
    await tester.enterText(find.byType(TextFormField).at(0), 'My Shop');
    await tester.enterText(find.byType(TextFormField).at(1), '03001234567');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'shop@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'Main Street 1\nLahore',
    );
    await _scrollDown(tester);
    await tester.tap(find.text('Save'));
    await _pump(tester);

    final ShopProfile saved = await store.load();
    expect(saved.shopName, 'My Shop');
    expect(saved.mobile, '03001234567');
    expect(saved.email, 'shop@example.com');
    expect(saved.address, 'Main Street 1\nLahore');
  });

  testWidgets('delete dialog requires DELETE before confirming', (
    WidgetTester tester,
  ) async {
    const ShopProfileStore store = ShopProfileStore();
    await tester.pumpWidget(_screen(const ShopProfileScreen(store: store)));
    await _pump(tester);
    await _scrollDown(tester);
    final Finder delete = find.text('Delete account');
    await tester.ensureVisible(delete);
    await tester.pumpAndSettle();
    await tester.tap(delete);
    await _pump(tester);

    Finder confirm = find.widgetWithText(TextButton, 'Delete');
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);

    await tester.enterText(find.byType(TextField).last, 'DEL');
    await _pump(tester);
    confirm = find.widgetWithText(TextButton, 'Delete');
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('language choice is saved locally', (WidgetTester tester) async {
    await tester.pumpWidget(_screen(const SettingsScreen()));
    await _pump(tester);

    final Finder languageRow = find.widgetWithText(SettingsRow, 'Language');
    await tester.ensureVisible(languageRow);
    await tester.pumpAndSettle();
    await tester.tap(languageRow);
    await tester.pumpAndSettle();

    final Finder urdu = find.text('اردو').last;
    await tester.ensureVisible(urdu);
    await tester.pumpAndSettle();
    await tester.tap(urdu);
    await tester.pumpAndSettle();

    expect(AppLocale.notifier.value, const Locale('ur'));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'ur');
  });
}
