import 'package:darzi_register/db/database_helper.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/screens/settings_screen.dart';
import 'package:darzi_register/screens/shop_profile_screen.dart';
import 'package:darzi_register/services/locale_store.dart';
import 'package:darzi_register/services/shop_profile.dart';
import 'package:darzi_register/services/theme_mode_store.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/ui/design/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tabler_icons_plus/tabler_icons_plus.dart';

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

  testWidgets('shop profile saves and loads a photo path', (
    WidgetTester tester,
  ) async {
    const ShopProfileStore store = ShopProfileStore();
    await store.save(
      const ShopProfile(
        shopName: 'Photo Shop',
        mobile: '03001234567',
        address: 'Main Street',
        photoPath: '/tmp/shop-photo.jpg',
      ),
    );

    final ShopProfile loaded = await store.load();
    expect(loaded.photoPath, '/tmp/shop-photo.jpg');
    expect(loaded.address, 'Main Street');
  });

  testWidgets('delete dialog requires DELETE before it can confirm', (
    WidgetTester tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
    await tester.binding.setSurfaceSize(const Size(800, 1400));

    const ShopProfileStore store = ShopProfileStore();
    await tester.pumpWidget(_screen(ShopProfileScreen(store: store)));
    await _pump(tester);
    final Finder deleteButton = find.text('Delete account');
    await tester.ensureVisible(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(deleteButton);
    await _pump(tester);

    Finder confirm = find.widgetWithText(TextButton, 'Delete');
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField).last, 'DEL');
    await _pump(tester);
    confirm = find.widgetWithText(TextButton, 'Delete');
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'DELETE');
    await _pump(tester);
    confirm = find.widgetWithText(TextButton, 'Delete');
    expect(tester.widget<TextButton>(confirm).onPressed, isNotNull);
  });

  testWidgets('language and theme choices survive a restart', (
    WidgetTester tester,
  ) async {
    await LocaleController.set(const Locale('ur'));
    await ThemeModeController.set(ThemeMode.dark);

    LocaleController.notifier.value = null;
    ThemeModeController.notifier.value = ThemeMode.system;
    await LocaleController.load();
    await ThemeModeController.load();

    expect(LocaleController.notifier.value, const Locale('ur'));
    expect(ThemeModeController.notifier.value, ThemeMode.dark);
  });

  testWidgets('AppIcons resolve to the approved Tabler constants', (
    WidgetTester tester,
  ) async {
    expect(AppIcons.shop, TablerIcons.buildingStore);
    expect(AppIcons.camera, TablerIcons.camera);
    expect(AppIcons.language, TablerIcons.language);
    expect(AppIcons.theme, TablerIcons.moon);
    expect(AppIcons.backup, TablerIcons.cloudUpload);
    expect(AppIcons.about, TablerIcons.infoCircle);
    expect(AppIcons.logout, TablerIcons.logout);
    expect(AppIcons.delete, TablerIcons.trash);
    expect(AppIcons.gallery, TablerIcons.photo);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox.shrink(),
      ),
    );
    expect(
      AppIcons.chevron(tester.element(find.byType(SizedBox))),
      TablerIcons.chevronLeft,
    );
  });

  testWidgets(
    'Settings screen fits narrow and wide screens in both locales and themes',
    (WidgetTester tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
        tester.view.platformDispatcher.clearTextScaleFactorTestValue();
      });

      for (final double width in <double>[320, 412]) {
        for (final Locale locale in <Locale>[
          const Locale('en'),
          const Locale('ur'),
        ]) {
          for (final ThemeData theme in <ThemeData>[
            AppTheme.light,
            AppTheme.dark,
          ]) {
            await tester.binding.setSurfaceSize(Size(width, 800));
            tester.view.platformDispatcher.textScaleFactorTestValue = 1.4;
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

            expect(find.byType(SettingsScreen), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }
      }
    },
  );
}
