/// Separator the backend expects between a city and its country.
const String kLocationSeparator = '&&&&&';
const String _kAllCountries = 'All';
const String _kOtherCountries = 'Others';
const String _kCityCountrySeparator = ', ';

/// Filters of the talent pool (web `filter_data`). Every list holds option
/// labels, which is what the backend receives.
class PoolFilters {
  const PoolFilters({
    this.country = '',
    this.cities = const [],
    this.genders = const [],
    this.industries = const [],
    this.sectors = const [],
    this.experience = const [],
    this.specializations = const [],
  });

  /// One country label, empty for none.
  final String country;

  /// "City, Country" strings.
  final List<String> cities;
  final List<String> genders;
  final List<String> industries;
  final List<String> sectors;
  final List<String> experience;
  final List<String> specializations;

  PoolFilters copyWith({
    String? country,
    List<String>? cities,
    List<String>? genders,
    List<String>? industries,
    List<String>? sectors,
    List<String>? experience,
    List<String>? specializations,
  }) => PoolFilters(
    country: country ?? this.country,
    cities: cities ?? this.cities,
    genders: genders ?? this.genders,
    industries: industries ?? this.industries,
    sectors: sectors ?? this.sectors,
    experience: experience ?? this.experience,
    specializations: specializations ?? this.specializations,
  );

  /// Filter groups that have a value, for the badge on the filter button.
  int get activeCount => [
    country.isNotEmpty,
    cities.isNotEmpty,
    genders.isNotEmpty,
    industries.isNotEmpty,
    sectors.isNotEmpty,
    experience.isNotEmpty,
    specializations.isNotEmpty,
  ].where((on) => on).length;

  bool get isEmpty => activeCount == 0;

  /// Every chosen value, for the removable chips under the search bar.
  List<String> get chipLabels => [
    if (country.isNotEmpty) country,
    ...cities,
    ...genders,
    ...industries,
    ...sectors,
    ...experience,
    ...specializations,
  ];

  /// Without [label]; a city can carry the same text as another value, so the
  /// first match in [chipLabels] order is removed.
  PoolFilters without(String label) {
    if (country == label) return copyWith(country: '');
    List<String> drop(List<String> values) =>
        values.contains(label) ? (List.of(values)..remove(label)) : values;
    if (cities.contains(label)) return copyWith(cities: drop(cities));
    if (genders.contains(label)) return copyWith(genders: drop(genders));
    if (industries.contains(label)) {
      return copyWith(industries: drop(industries));
    }
    if (sectors.contains(label)) return copyWith(sectors: drop(sectors));
    if (experience.contains(label)) {
      return copyWith(experience: drop(experience));
    }
    return copyWith(specializations: drop(specializations));
  }

  /// Body of `/pool_dashboard_search_filter` (web `mellie_search_function`).
  /// [firstPageFlags] adds the two flags the web sends when returning to page 1.
  Map<String, dynamic> toRequest({
    required String searchText,
    required int page,
    bool firstPageFlags = false,
  }) => {
    'flag': firstPageFlags ? 'filter_in_search' : '',
    'pagination_flag': firstPageFlags ? 'first_page' : '',
    'search_text': searchText,
    'page_number': page,
    'functional_specification': specializations,
    'gender': genders,
    'industry_sector': industries,
    'sector': sectors,
    'experience': experience,
    'job_type': const <String>[],
    'location_preference': const <String>[],
    'willing_to_relocate': const <String>[],
    'location': [
      for (final city in cities)
        city.split(_kCityCountrySeparator).join(kLocationSeparator),
    ],
    'country': country.isEmpty
        ? const <String>[]
        : [country == _kAllCountries ? _kOtherCountries : country],
  };
}
