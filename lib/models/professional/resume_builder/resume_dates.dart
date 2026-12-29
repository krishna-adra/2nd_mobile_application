/// A month and year as the date pickers hold them (web `naviDateHelpers`).
/// [month] is 0-based, [year] a four digit year; either may be empty.
class MonthYear {
  const MonthYear({this.month = '', this.year = ''});

  static const empty = MonthYear();

  /// "2024-09" (what Navi already knows) -> picker value; "2024" fills only the year.
  factory MonthYear.known(Object? text) {
    final m = RegExp(r'^(\d{4})(?:-(\d{1,2}))?')
        .firstMatch('${text ?? ''}'.trim());
    if (m == null) return empty;
    return MonthYear(
      month: m.group(2) == null ? '' : '${int.parse(m.group(2)!) - 1}',
      year: m.group(1)!,
    );
  }

  final String month;
  final String year;

  bool get hasDate => month.isNotEmpty && year.isNotEmpty;

  int get index => int.parse(year) * 12 + int.parse(month);

  /// "Jul 2015".
  String label(List<String> months) => '${months[int.parse(month)]} $year';

  /// "2015-07" for the profile update payload; empty without a full date.
  String get yearMonth => hasDate
      ? '$year-${(int.parse(month) + 1).toString().padLeft(2, '0')}'
      : '';

  MonthYear copyWith({String? month, String? year}) =>
      MonthYear(month: month ?? this.month, year: year ?? this.year);

  /// True when the date is after the current month.
  bool isFuture([DateTime? now]) {
    final n = now ?? DateTime.now();
    if (!hasDate) return false;
    final y = int.parse(year);
    final m = int.parse(month);
    return y > n.year || (y == n.year && m > n.month - 1);
  }
}

/// Years offered in the pickers: this year back [yearsBack] years.
List<int> yearOptions({int yearsBack = 60, DateTime? now}) {
  final current = (now ?? DateTime.now()).year;
  return List.generate(yearsBack + 1, (i) => current - i);
}

/// The error for a date range answer, or empty when it is fine.
String dateRangeError(
  MonthYear start,
  MonthYear end, {
  required bool isPresent,
  DateTime? now,
}) {
  if (!start.hasDate) return '';
  if (start.isFuture(now)) return "The start date can't be in the future.";
  if (!isPresent && end.hasDate && end.index < start.index) {
    return 'The end date is before the start date.';
  }
  return '';
}

/// "INR 1000 - 2000 per Year" answer sent for a pay range.
String payAnswer(String currency, String period, String low, String high) {
  final range = low.isNotEmpty && high.isNotEmpty
      ? '$low - $high'
      : (low.isNotEmpty ? low : high);
  return '$currency $range per $period';
}

/// How much one tap of + / - changes a pay figure.
int payStep(String currency, String period) => currency == 'INR'
    ? (period == 'Year' ? 100000 : 10000)
    : (period == 'Year' ? 5000 : 500);
