import '../../models/employer/pool_filters.dart';
import '../../models/employer/pool_page.dart';

const String _kOthers = 'Others';
const String _kLessThan15 = 'Less than 15Yrs';
const String _kFifteenTo25 = '15 Yrs to 25 Yrs';
const String _kOver25 = '25 Yrs +';
const int _kMidMinYears = 15;
const int _kSeniorMinYears = 25;
const List<String> _kNamedCountries = ['India', 'United States'];

List<String> _strings(Object? value) => switch (value) {
  List() => [for (final v in value) '$v'],
  null => const [],
  _ => ['$value'],
};

bool _anyOf(List<String> wanted, List<String> have) =>
    wanted.isEmpty || wanted.any(have.contains);

bool _experienceMatches(List<String> wanted, int years) {
  if (wanted.isEmpty) return true;
  return wanted.any(
    (label) => switch (label) {
      _kLessThan15 => years < _kMidMinYears,
      _kFifteenTo25 => years >= _kMidMinYears && years <= _kSeniorMinYears,
      _kOver25 => years > _kSeniorMinYears,
      _ => false,
    },
  );
}

bool _countryMatches(List<String> wanted, String location) {
  if (wanted.isEmpty) return true;
  final country = location.split(', ').last;
  return wanted.any(
    (c) => c == _kOthers ? !_kNamedCountries.contains(country) : c == country,
  );
}

bool _cityMatches(List<String> wanted, String location) {
  if (wanted.isEmpty) return true;
  return wanted.any(
    (c) =>
        c.split(kLocationSeparator).join(', ').toLowerCase() ==
        location.toLowerCase(),
  );
}

bool _textMatches(String text, Map<String, dynamic> profile) {
  final terms = text
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty);
  if (terms.isEmpty) return true;
  final haystack = [
    profile['about'],
    profile['location'],
    ..._strings(profile['industry_sector']),
    ..._strings(profile['functional_specification']),
    '${profile['experience']}',
    '${profile['skills']}',
  ].join(' ').toLowerCase();
  return terms.every(haystack.contains);
}

/// Mock mode only: the fixture ignores the request, so the filters would seem
/// to do nothing. This applies a `pool_dashboard_search_filter` [body] to the
/// fixture [data] (search text, every filter, paging) the way the backend is
/// expected to, so the pool can be demoed without a server.
Map<String, dynamic> filterMockPool(
  Map<String, dynamic> data,
  Map<String, dynamic> body,
) {
  final all = [
    for (final p in data['final_result'] as List? ?? const [])
      if (p is Map<String, dynamic>) p,
  ];
  final matches = all.where((p) {
    final location = '${p['location'] ?? ''}';
    final years = (p['yrs_of_experience'] as num?)?.toInt() ?? 0;
    return _textMatches('${body['search_text'] ?? ''}', p) &&
        _countryMatches(_strings(body['country']), location) &&
        _cityMatches(_strings(body['location']), location) &&
        _anyOf(_strings(body['gender']), _strings(p['gender'])) &&
        _anyOf(
          _strings(body['industry_sector']),
          _strings(p['industry_sector']),
        ) &&
        _anyOf(_strings(body['sector']), _strings(p['sector'])) &&
        _anyOf(
          _strings(body['functional_specification']),
          _strings(p['functional_specification']),
        ) &&
        _experienceMatches(_strings(body['experience']), years);
  }).toList();
  final requested = (body['page_number'] as num?)?.toInt() ?? 1;
  final page = requested < 1 ? 1 : requested;
  final start = (page - 1) * kPoolPageSize;
  final slice = matches.skip(start).take(kPoolPageSize).toList();
  return {
    ...data,
    'total_professionals': matches.length,
    'final_result': slice,
  };
}
