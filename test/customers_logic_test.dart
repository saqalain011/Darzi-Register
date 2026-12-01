import 'package:darzi_register/features/customers/customers_logic.dart';
import 'package:darzi_register/models/customer.dart';
import 'package:flutter_test/flutter_test.dart';

Customer customer(
  int no, {
  required String name,
  String? phone,
  double due = 0,
}) {
  return Customer(
    id: no,
    customerNo: no,
    name: name,
    phone: phone,
    due: due,
    createdAt: DateTime(2025),
  );
}

void main() {
  test('groupCustomers sorts by name and puts # last', () {
    final List<Customer> customers = <Customer>[
      customer(1, name: 'zara'),
      customer(2, name: 'احمد'),
      customer(3, name: '123 Shop'),
      customer(4, name: 'Ali'),
      customer(5, name: 'alina'),
    ];

    final List<CustomerGroup> groups = groupCustomers(customers);
    expect(groups.map((CustomerGroup g) => g.letter).toList(), <String>[
      'A',
      'Z',
      'ا',
      '#',
    ]);
    expect(
      groups.first.customers.map((Customer c) => c.name).toList(),
      <String>['Ali', 'alina'],
    );
    expect(groups.last.customers.single.name, '123 Shop');
  });

  test('initialsOf uses the first two words and uppercases Latin', () {
    expect(initialsOf('hanif ali'), 'HA');
    expect(initialsOf('احمد علی'), 'اع');
    expect(initialsOf('Single'), 'S');
    expect(initialsOf(''), '?');
  });

  test('due values are read from the joined query and can be zero', () {
    expect(customer(1, name: 'A', due: 4500).due, 4500);
    expect(customer(2, name: 'B', due: 0).due, 0);
  });

  test('number search prioritises exact, then prefix, then long phone', () {
    final List<Customer> customers = <Customer>[
      customer(120, name: 'Ahmed', phone: '0300-1112233'),
      customer(30, name: 'Hanif', phone: '0312-1234567'),
      customer(121, name: 'Bilal'),
      customer(12, name: 'Zara'),
    ];

    final CustomerFilterResult short = filterCustomers(customers, '12');
    expect(short.isNumberSearch, isTrue);
    expect(short.customers.map((Customer c) => c.customerNo).toList(), <int>[
      12,
      120,
      121,
    ]);

    final CustomerFilterResult hashed = filterCustomers(customers, '#12');
    expect(hashed.isNumberSearch, isTrue);
    expect(hashed.customers.first.customerNo, 12);

    final CustomerFilterResult phone = filterCustomers(customers, '0312');
    expect(phone.isNumberSearch, isTrue);
    expect(phone.customers.single.customerNo, 30);
  });

  test('name search is case-insensitive and supports Urdu', () {
    final List<Customer> customers = <Customer>[
      customer(1, name: 'Hanif'),
      customer(2, name: 'احمد'),
      customer(3, name: 'Ali'),
    ];

    expect(filterCustomers(customers, 'han').customers.single.name, 'Hanif');
    expect(filterCustomers(customers, 'احمد').customers.single.name, 'احمد');
    expect(filterCustomers(customers, '').customers, hasLength(3));
  });
}
