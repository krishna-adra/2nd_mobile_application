import '../common/json_read.dart';

final RegExp _yearOnly = RegExp(r'^\d{4}$');

/// An education entry. Dates arrive as a year ("2016") or `YYYY-MM`.
class Education {
  const Education({
    required this.id,
    required this.degreeLevel,
    required this.specialisation,
    required this.instituteName,
    required this.instituteLocation,
    required this.startDate,
    required this.endDate,
    required this.period,
  });

  factory Education.fromJson(Map<String, dynamic> json) {
    final start = readString(json, 'start_date').trim();
    final end = readString(json, 'end_date').trim();
    final from = monthYear(start);
    final to = monthYear(end);
    return Education(
      id: readInt(json, 'id'),
      degreeLevel: readString(json, 'degree_level'),
      specialisation: readString(json, 'specialisation'),
      instituteName: readString(json, 'institute_name'),
      instituteLocation: readString(json, 'institute_location'),
      startDate: _toMonth(start),
      endDate: _toMonth(end),
      period: from.isEmpty || to.isEmpty ? '$from$to' : '$from – $to',
    );
  }

  final int id;
  final String degreeLevel;
  final String specialisation;
  final String instituteName;
  final String instituteLocation;

  /// `YYYY-MM`, normalised the way the web profile does before editing.
  final String startDate;
  final String endDate;

  /// Display text such as "2014 – 2016".
  final String period;

  static String _toMonth(String raw) =>
      _yearOnly.hasMatch(raw) ? '$raw-01' : raw;
}
