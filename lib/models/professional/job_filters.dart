const String _allCountries = 'All';
const String _otherCountries = 'Others';
const String _openedStatus = 'opened';

/// Choices made in the Filters sheet for the All jobs list.
class JobFilters {
  const JobFilters({
    this.workplaceTypes = const [],
    this.country = '',
    this.cities = const [],
    this.sectors = const [],
    this.specialisations = const [],
    this.jobTypes = const [],
  });

  final List<String> workplaceTypes;
  final String country;

  /// "City, Country" labels.
  final List<String> cities;
  final List<String> sectors;
  final List<String> specialisations;
  final List<String> jobTypes;

  /// How many filter groups have a value (the badge on the filter button).
  int get activeCount =>
      [
        workplaceTypes,
        cities,
        sectors,
        specialisations,
        jobTypes,
      ].where((l) => l.isNotEmpty).length +
      (country.isEmpty ? 0 : 1);

  bool get isEmpty => activeCount == 0;

  JobFilters copyWith({
    List<String>? workplaceTypes,
    String? country,
    List<String>? cities,
    List<String>? sectors,
    List<String>? specialisations,
    List<String>? jobTypes,
  }) {
    return JobFilters(
      workplaceTypes: workplaceTypes ?? this.workplaceTypes,
      country: country ?? this.country,
      cities: cities ?? this.cities,
      sectors: sectors ?? this.sectors,
      specialisations: specialisations ?? this.specialisations,
      jobTypes: jobTypes ?? this.jobTypes,
    );
  }

  /// Body for `/admin_jobs_meilisearch`, shaped like the web's `get_payload`.
  /// [page] is 1-based.
  Map<String, dynamic> toPayload({
    required String searchText,
    required int page,
  }) {
    return {
      'skills': <String>[],
      'sector': sectors,
      'specialisation': specialisations,
      'workplace_type': workplaceTypes,
      'location': [for (final c in cities) _cityEntry(c)],
      'cities': cities,
      'job_type': jobTypes,
      'work_schedule': <String>[],
      'job_status': [_openedStatus],
      'plan': <String>[],
      'ctc_range': '',
      'country': country == _allCountries ? _otherCountries : country,
      'search_text': searchText,
      'page_number': page,
    };
  }

  static Map<String, String> _cityEntry(String label) {
    final parts = label.split(',').map((p) => p.trim()).toList();
    return {'city': parts.first, 'country': parts.length > 1 ? parts[1] : ''};
  }
}
