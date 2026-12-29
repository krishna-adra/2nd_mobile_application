import 'package:intl/intl.dart';

import 'job.dart';

const int _minutesPerHour = 60;
const int _hoursPerDay = 24;
const int _daysPerWeek = 7;
const int _daysPerMonth = 30;
const int _daysPerYear = 365;
final RegExp _httpDate = RegExp(r'(\d{1,2}) ([A-Za-z]{3}) \d{4}');

const Set<String> _blankMarkers = {'nan', 'null', 'none', 'undefined'};

/// Recommendation text ready to show: trimmed, and empty when it is missing,
/// whitespace or a data placeholder such as 'nan'.
String cleanRecommendationText(String? raw) {
  final text = (raw ?? '').trim();
  return _blankMarkers.contains(text.toLowerCase()) ? '' : text;
}

String _plural(int count, String unit) =>
    '$count $unit${count == 1 ? '' : 's'} ago';

/// Display text derived from a [Job]'s dates.
extension JobFormatting on Job {
  /// [recommendedNotes] when they hold real text, else an empty string.
  String get recommendedNotesText => cleanRecommendationText(recommendedNotes);

  DateTime? get _created => DateTime.tryParse(createdAt);

  /// "Posted 2 days ago", or an empty string when the date is unknown.
  String postedAgo({DateTime? now}) {
    final created = _created;
    if (created == null) return '';
    final age = (now ?? DateTime.now()).difference(created);
    final days = age.inDays;
    final label = switch (days) {
      0 when age.inMinutes < _minutesPerHour => 'just now',
      0 => _plural(age.inHours.clamp(1, _hoursPerDay - 1), 'hour'),
      < _daysPerWeek => _plural(days, 'day'),
      < _daysPerMonth => _plural(days ~/ _daysPerWeek, 'week'),
      < _daysPerYear => _plural(days ~/ _daysPerMonth, 'month'),
      _ => _plural(days ~/ _daysPerYear, 'year'),
    };
    return 'Posted $label';
  }

  /// "Posted 15 Oct" for the detail header.
  String get postedOn {
    final created = _created;
    return created == null
        ? ''
        : 'Posted ${DateFormat('d MMM').format(created)}';
  }

  /// "Applied 24 Jul" from the backend's HTTP-style `applied_on` date.
  String get appliedOnLabel {
    final match = _httpDate.firstMatch(appliedOn);
    return match == null ? '' : 'Applied ${match.group(1)} ${match.group(2)}';
  }

  /// Extra "Title: bullets" blocks only external (non-sponsored) jobs carry:
  /// seniority and functional specification. "nan" values come from the
  /// scraped feed and are hidden (web: `JobNonSponsoredDetails`).
  List<({String title, List<String> values})> get externalDetails {
    bool usable(String v) => v.trim().isNotEmpty && v.trim() != 'nan';
    if (isSponsored) return const [];
    return [
      if (usable(seniority)) (title: 'Seniority', values: [seniority.trim()]),
      if (usable(functionalSpecification))
        (
          title: 'Functional Specification',
          values: [
            for (final v in functionalSpecification.split(','))
              if (v.trim().isNotEmpty) v.trim(),
          ],
        ),
      if (usable(functionalSpecificationOthers))
        (
          title: 'Functional Specification',
          values: [functionalSpecificationOthers.trim()],
        ),
    ];
  }
}
