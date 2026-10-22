import 'package:intl/intl.dart';

const String _kIndia = 'India';

/// How an employer is billed: Indian accounts pay in rupees (with GST), every
/// other country in dollars (web: `currency === "dollars"`).
enum EmployerCurrency {
  inr(key: 'inr', symbol: '₹', locale: 'en_IN', pattern: '#,##,##0.##'),
  usd(key: 'usd', symbol: r'$', locale: 'en_US', pattern: '#,##0.##');

  const EmployerCurrency({
    required this.key,
    required this.symbol,
    required this.locale,
    required this.pattern,
  });

  /// Key used by the plan json and the payment payload (`currency`).
  final String key;
  final String symbol;
  final String locale;
  final String pattern;

  static EmployerCurrency forCountry(String country) =>
      country == _kIndia ? inr : usd;

  bool get hasGst => this == inr;

  /// "₹1,50,000" or "$15,000"; fractions only when the amount has them.
  String format(num amount) =>
      '$symbol${NumberFormat(pattern, locale).format(amount)}';
}
