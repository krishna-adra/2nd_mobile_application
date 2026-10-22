import 'package:intl/intl.dart';

const String _zoneKolkata = 'Asia/Kolkata';
const String _zoneEastern = 'America/New_York';
const Duration _kolkataOffset = Duration(hours: 5, minutes: 30);
const Duration _easternStandard = Duration(hours: -5);
const Duration _easternDaylight = Duration(hours: -4);
const Duration _eventClockShift = Duration(hours: 5, minutes: 30);
const int _dstStartMonth = DateTime.march;
const int _dstEndMonth = DateTime.november;
const int _dstStartSundayOrdinal = 2;
const int _dstEndSundayOrdinal = 1;
const int _dstSwitchHourLocal = 2;

/// Session wall-clock maths (web: `createDateInTZ`, `check_event_date`).
/// Only the three zones the web uses are supported: IST, UTC and US Eastern.
abstract final class SessionTime {
  static const String ist = _zoneKolkata;
  static const String eastern = _zoneEastern;

  /// Repairs malformed API times such as "1:00:" or "13:5:" into "HH:mm".
  static String sanitize(String? raw) {
    if (raw == null || raw.isEmpty) return '00:00';
    final parts = raw.replaceAll(RegExp(r':+$'), '').trim().split(':');
    if (parts.length < 2) return '00:00';
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }

  /// The instant at which [date] (yyyy-MM-dd) and [time] (HH:mm) occur on a
  /// wall clock in [zone].
  static DateTime toUtc(String date, String time, String zone) {
    final wall = DateTime.tryParse('${date}T${sanitize(time)}:00Z');
    if (wall == null) {
      return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    }
    final guess = wall.subtract(_standardOffset(zone));
    return wall.subtract(_offsetAt(zone, guess));
  }

  /// [utc] re-expressed as a wall clock in [zone] (kept as a UTC DateTime so
  /// formatters print the wall fields unchanged).
  static DateTime wallClock(DateTime utc, String zone) =>
      utc.add(_offsetAt(zone, utc));

  /// "Nov 11, 2026, 6:00 PM IST".
  static String dateTimeLabel(DateTime utc, String zone, String label) =>
      '${DateFormat('MMM d, y, h:mm a').format(wallClock(utc, zone))} $label';

  /// "6:00 PM IST".
  static String timeLabel(DateTime utc, String zone, String label) =>
      '${DateFormat('h:mm a').format(wallClock(utc, zone))} $label';

  /// "EDT" in US daylight time, otherwise "EST".
  static String easternAbbreviation(DateTime utc) =>
      _isEasternDaylight(utc) ? 'EDT' : 'EST';

  /// Whether a one-time external event has already started. The backend
  /// stores IST wall time labelled as GMT, hence the 5h30 shift.
  static bool isEventFinished(DateTime? eventDateTime, DateTime now) {
    if (eventDateTime == null) return false;
    return !eventDateTime.subtract(_eventClockShift).isAfter(now);
  }

  /// Parses the backend's `event_date_time` ("Tue, 03 Nov 2026 07:00:00 GMT")
  /// or an ISO string; null when empty or unreadable.
  static DateTime? parseEventDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = _httpDate.firstMatch(raw);
    if (match == null) return DateTime.tryParse(raw)?.toUtc();
    final month = _months.indexOf(match.group(2)!.toLowerCase()) + 1;
    if (month == 0) return null;
    return DateTime.utc(
      int.parse(match.group(3)!),
      month,
      int.parse(match.group(1)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
    );
  }

  /// "3 November 2026 7:00 AM", the way the web lists external events.
  static String eventDateLabel(DateTime utc) =>
      '${DateFormat('d MMMM y').format(utc)} ${DateFormat('h:mm a').format(utc)}';

  static final RegExp _httpDate = RegExp(
    r'(\d{1,2}) ([A-Za-z]{3}) (\d{4}) (\d{2}):(\d{2})',
  );
  static const List<String> _months = [
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];

  static Duration _standardOffset(String zone) => switch (zone) {
    _zoneKolkata => _kolkataOffset,
    _zoneEastern => _easternStandard,
    _ => Duration.zero,
  };

  static Duration _offsetAt(String zone, DateTime utc) {
    if (zone != _zoneEastern) return _standardOffset(zone);
    return _isEasternDaylight(utc) ? _easternDaylight : _easternStandard;
  }

  static bool _isEasternDaylight(DateTime utc) {
    final year = utc.year;
    final start = _nthSunday(year, _dstStartMonth, _dstStartSundayOrdinal)
        .add(const Duration(hours: _dstSwitchHourLocal))
        .subtract(_easternStandard);
    final end = _nthSunday(year, _dstEndMonth, _dstEndSundayOrdinal)
        .add(const Duration(hours: _dstSwitchHourLocal))
        .subtract(_easternDaylight);
    return !utc.isBefore(start) && utc.isBefore(end);
  }

  static DateTime _nthSunday(int year, int month, int ordinal) {
    final first = DateTime.utc(year, month);
    final offset = (DateTime.sunday - first.weekday) % DateTime.daysPerWeek;
    return first.add(
      Duration(days: offset + (ordinal - 1) * DateTime.daysPerWeek),
    );
  }
}
