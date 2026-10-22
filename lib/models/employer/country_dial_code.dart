/// A country in the phone field's code picker.
class CountryDialCode {
  const CountryDialCode({
    required this.name,
    required this.iso,
    required this.dial,
  });

  factory CountryDialCode.fromJson(Map<String, dynamic> json) =>
      CountryDialCode(
        name: (json['name'] ?? '') as String,
        iso: (json['iso'] ?? '') as String,
        dial: (json['dial'] ?? '') as String,
      );

  final String name;

  /// Lower-case ISO alpha-2 code, e.g. `in`.
  final String iso;

  /// Calling code without the plus, e.g. `91` (how the web sends it).
  final String dial;

  String get label => '+$dial';
}
