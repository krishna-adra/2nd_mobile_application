const int _kMaxInitials = 2;

/// Up to two capital letters from an organisation name: "Northwind Labs" is
/// "NL", "Acme" is "A". Empty when the name has no letters.
String orgInitials(String name) {
  final words = name
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && RegExp(r'[A-Za-z0-9]').hasMatch(w[0]))
      .toList();
  return words.take(_kMaxInitials).map((w) => w[0]).join().toUpperCase();
}
