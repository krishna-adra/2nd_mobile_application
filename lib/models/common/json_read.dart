/// Small helpers for reading loosely typed backend JSON without crashing on
/// nulls or numbers sent as strings.
String readString(Map<String, dynamic> json, String key) =>
    (json[key] ?? '').toString();

int readInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? 0;
}

List<Map<String, dynamic>> readList(Object? value) =>
    (value is List ? value : const [])
        .whereType<Map<String, dynamic>>()
        .toList();

const List<String> _kMonthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

final RegExp _rfcDate = RegExp(r'(\d{1,2}) ([A-Za-z]{3}) (\d{4})');

/// "Wed, 12 Oct 2026 10:00:00 GMT" or an ISO date -> "12 Oct 2026"; empty when unparseable.
String shortDate(String raw) {
  final rfc = _rfcDate.firstMatch(raw);
  if (rfc != null) {
    return '${int.parse(rfc.group(1)!)} ${rfc.group(2)} ${rfc.group(3)}';
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return '';
  return '${parsed.day} ${_kMonthNames[parsed.month - 1]} ${parsed.year}';
}

/// "2020-03" -> "Mar 2020"; "2016" stays "2016"; "Present" and "" pass through.
String monthYear(String raw) {
  final parts = raw.split('-');
  if (parts.length < 2) return raw;
  final month = int.tryParse(parts[1]);
  if (month == null || month < 1 || month > 12) return raw;
  return '${_kMonthNames[month - 1]} ${parts[0]}';
}

String monthName(int month) => _kMonthNames[month - 1];
