import 'package:darzi_register/features/customers/customers_repository.dart';
import 'package:darzi_register/l10n/generated/app_localizations.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:darzi_register/screens/customers_screen.dart';
import 'package:darzi_register/theme.dart';
import 'package:darzi_register/widgets/customer_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Customer sample(
  int no, {
  required String name,
  String? phone,
  double due = 0,
  bool hasOrders = false,
}) {
  return Customer(
    id: no,
    customerNo: no,
    name: name,
    phone: phone,
    due: due,
    hasOrders: hasOrders,
    createdAt: DateTime(2025),
  );
}

Widget harness(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: child,
  );
}

Future<void> settleLoad(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pumpAndSettle();
}

Finder groupLetter(String letter) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is Text && widget.data == letter && widget.style?.fontSize == 15,
);

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  final List<Customer> customers = <Customer>[
    sample(
      12,
      name: 'Hanif',
      phone: '0342-1234567',
      due: 4500,
      hasOrders: true,
    ),
    sample(120, name: 'Ali', phone: '0300-1112233'),
    sample(121, name: 'Zara', phone: '0312-9998877'),
  ];

  testWidgets('groups, searches by name, number and phone', (
    WidgetTester tester,
  ) async {
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
    await tester.binding.setSurfaceSize(const Size(800, 1000));

    final CustomersRepository repository = CustomersRepository(
      fetchCustomers: () async => List<Customer>.from(customers),
    );
    await tester.pumpWidget(harness(CustomersScreen(repository: repository)));
    await settleLoad(tester);

    expect(find.text('3 customers'), findsOneWidget);
    expect(groupLetter('A'), findsOneWidget);
    expect(groupLetter('H'), findsOneWidget);
    expect(groupLetter('Z'), findsOneWidget);
    expect(find.byType(CustomerTile), findsNWidgets(3));
    expect(find.byType(FloatingActionButton), findsNothing);

    await search(tester, 'ali');
    expect(find.byType(CustomerTile), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);

    await search(tester, '12');
    expect(find.byType(CustomerTile), findsNWidgets(3));
    expect(groupLetter('A'), findsNothing);
    expect(find.text('#12'), findsOneWidget);

    await search(tester, '0312');
    expect(find.byType(CustomerTile), findsOneWidget);
    expect(find.text('Zara'), findsOneWidget);
  });

  testWidgets('empty and no-result states', (WidgetTester tester) async {
    List<Customer> data = <Customer>[];
    final CustomersRepository repository = CustomersRepository(
      fetchCustomers: () async => List<Customer>.from(data),
    );
    await tester.pumpWidget(harness(CustomersScreen(repository: repository)));
    await settleLoad(tester);

    expect(find.text('No customers yet'), findsOneWidget);
    expect(find.text('Add customer'), findsOneWidget);

    data = <Customer>[sample(1, name: 'Hanif')];
    final CustomersScreenState state = tester.state<CustomersScreenState>(
      find.byType(CustomersScreen),
    );
    final Future<void> reloading = state.reload();
    await tester.pump(const Duration(milliseconds: 450));
    await reloading;
    await tester.pumpAndSettle();

    await search(tester, 'zzz');
    expect(find.text('No matching customers'), findsOneWidget);
    expect(find.text('Clear search'), findsOneWidget);
  });
}
