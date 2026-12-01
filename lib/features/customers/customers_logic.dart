import '../../models/customer.dart';

/// One first-letter group in the Customers list.
class CustomerGroup {
  const CustomerGroup({required this.letter, required this.customers});

  final String letter;
  final List<Customer> customers;
}

/// Result of [filterCustomers].
class CustomerFilterResult {
  const CustomerFilterResult({
    required this.customers,
    required this.isNumberSearch,
  });

  final List<Customer> customers;
  final bool isNumberSearch;
}

int _firstCodePoint(String text) => text.runes.first;

String _firstLetter(String name) {
  final String trimmed = name.trim();
  if (trimmed.isEmpty) return '#';
  final String first = String.fromCharCode(_firstCodePoint(trimmed));
  final bool isLetter = RegExp(r'\p{L}', unicode: true).hasMatch(first);
  if (!isLetter) return '#';
  final bool isLatin = RegExp(r'^[A-Za-z]$').hasMatch(first);
  return isLatin ? first.toUpperCase() : first;
}

String _initial(String word) {
  if (word.isEmpty) return '';
  final String first = String.fromCharCode(_firstCodePoint(word));
  return RegExp(r'^[a-z]$').hasMatch(first) ? first.toUpperCase() : first;
}

/// First letter of the first two words, e.g. "Hanif Ali" -> "HA".
String initialsOf(String name) {
  final List<String> words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  final String first = _initial(words.first);
  if (words.length < 2) return first;
  return '$first${_initial(words[1])}';
}

String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

int _defaultCompare(String a, String b) =>
    a.toLowerCase().compareTo(b.toLowerCase());

/// Sorts by name and groups by first letter; '#' is always last.
List<CustomerGroup> groupCustomers(
  List<Customer> customers, {
  Comparator<String>? compare,
}) {
  final Comparator<String> comparator = compare ?? _defaultCompare;
  final List<Customer> sorted = List<Customer>.from(customers)
    ..sort((Customer a, Customer b) => comparator(a.name, b.name));

  final Map<String, List<Customer>> buckets = <String, List<Customer>>{};
  for (final Customer customer in sorted) {
    final String letter = _firstLetter(customer.name);
    buckets.putIfAbsent(letter, () => <Customer>[]).add(customer);
  }

  final List<String> letters = buckets.keys.toList()
    ..sort((String a, String b) {
      if (a == '#') return 1;
      if (b == '#') return -1;
      return comparator(a, b);
    });

  return <CustomerGroup>[
    for (final String letter in letters)
      CustomerGroup(letter: letter, customers: buckets[letter]!),
  ];
}

/// Searches by customer number, name or phone digits.
CustomerFilterResult filterCustomers(
  List<Customer> customers,
  String query, {
  Comparator<String>? compare,
}) {
  final Comparator<String> comparator = compare ?? _defaultCompare;
  final String term = query.trim().replaceFirst(RegExp(r'^#'), '').trim();
  if (term.isEmpty) {
    final List<Customer> all = List<Customer>.from(customers)
      ..sort((Customer a, Customer b) => comparator(a.name, b.name));
    return CustomerFilterResult(customers: all, isNumberSearch: false);
  }

  final List<Customer> sortedByName = List<Customer>.from(customers)
    ..sort((Customer a, Customer b) => comparator(a.name, b.name));
  final String digits = _digits(term);

  if (digits == term) {
    final int? exactNumber = int.tryParse(digits);
    final List<Customer> exact = sortedByName
        .where(
          (Customer c) => exactNumber != null && c.customerNo == exactNumber,
        )
        .toList();
    final List<Customer> starts = sortedByName
        .where(
          (Customer c) =>
              c.customerNo.toString().startsWith(digits) &&
              (exactNumber == null || c.customerNo != exactNumber),
        )
        .toList();
    final List<Customer> result = <Customer>[...exact, ...starts];
    if (digits.length >= 4) {
      result.addAll(
        sortedByName.where(
          (Customer c) =>
              _digits(c.phone ?? '').contains(digits) && !result.contains(c),
        ),
      );
    }
    return CustomerFilterResult(customers: result, isNumberSearch: true);
  }

  final String lowered = term.toLowerCase();
  final bool phoneAllowed = digits.length >= 4;
  final List<Customer> result = sortedByName.where((Customer c) {
    final bool nameMatch = c.name.toLowerCase().contains(lowered);
    final bool phoneMatch =
        phoneAllowed && _digits(c.phone ?? '').contains(digits);
    return nameMatch || phoneMatch;
  }).toList();
  return CustomerFilterResult(customers: result, isNumberSearch: false);
}
