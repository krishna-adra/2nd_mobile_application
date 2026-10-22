/// Separator the backend expects between a city and its country in `location`.
const String _kLocationSeparator = '&&&&&';

/// Skills and cities chosen in the applicants filter sheet.
class ApplicantFilters {
  const ApplicantFilters({this.skills = const [], this.cities = const []});

  final List<String> skills;

  /// "Pune, India" as the web builds it from a Google place.
  final List<String> cities;

  bool get isEmpty => skills.isEmpty && cities.isEmpty;

  /// Number of chosen values, for the filter button badge.
  int get count => skills.length + cities.length;

  ApplicantFilters copyWith({List<String>? skills, List<String>? cities}) =>
      ApplicantFilters(
        skills: skills ?? this.skills,
        cities: cities ?? this.cities,
      );

  /// Body of `/filter_professionals`: "Pune, India" becomes "Pune&&&&&India".
  Map<String, dynamic> toPayload(String jobId) => {
    'job_id': int.tryParse(jobId) ?? jobId,
    'skills': skills,
    'location': [
      for (final city in cities)
        city.split(',').map((part) => part.trim()).join(_kLocationSeparator),
    ],
  };
}
