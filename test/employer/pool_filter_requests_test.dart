import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/employer/pool_filters.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/pool_mock_filter.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';

import '../support/memory_token_storage.dart';

/// The body the web builds in `mellie_search_function` for one filter: every
/// key present, lists empty unless the filter fills them.
Map<String, dynamic> _web({
  String flag = '',
  String paginationFlag = '',
  String search = '',
  int page = 1,
  List<String> functional = const [],
  List<String> gender = const [],
  List<String> industry = const [],
  List<String> sector = const [],
  List<String> experience = const [],
  List<String> location = const [],
  List<String> country = const [],
}) =>
    {
      'flag': flag,
      'pagination_flag': paginationFlag,
      'search_text': search,
      'page_number': page,
      'functional_specification': functional,
      'gender': gender,
      'industry_sector': industry,
      'sector': sector,
      'experience': experience,
      'job_type': <String>[],
      'location_preference': <String>[],
      'willing_to_relocate': <String>[],
      'location': location,
      'country': country,
    };

Map<String, dynamic> _fixture() => (jsonDecode(File('assets/mock/employer/pool_dashboard_search_filter.json').readAsStringSync()) as Map<String, dynamic>)['data'] as Map<String, dynamic>;

List<String> _ids(Map<String, dynamic> page) => [for (final p in page['final_result'] as List) (p as Map<String, dynamic>)['professional_id'] as String];

void main() {
  late List<(String, Map<String, dynamic>)> calls;
  late EmployerPoolStore store;

  setUp(() {
    calls = [];
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        calls.add((request.url.path, request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>));
        return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': {'total_professionals': 30, 'final_result': [for (var i = 0; i < 10; i++) {'professional_id': 'p${calls.length}-$i'}]}}), 200);
      }),
    );
    store = EmployerPoolStore(EmployerPoolService(api));
  });

  Map<String, dynamic> sent() => calls.last.$2;

  group('request bodies match the web, one filter at a time', () {
    final cases = <String, (PoolFilters, Map<String, dynamic>)>{
      'country': (const PoolFilters(country: 'India'), _web(country: ['India'])),
      'country All is Others': (const PoolFilters(country: 'All'), _web(country: ['Others'])),
      'cities': (const PoolFilters(cities: ['Pune, India', 'Austin, United States']), _web(location: ['Pune&&&&&India', 'Austin&&&&&United States'])),
      'gender': (const PoolFilters(genders: ['Female']), _web(gender: ['Female'])),
      'industry': (const PoolFilters(industries: ['Finance', 'Retail']), _web(industry: ['Finance', 'Retail'])),
      'sectors': (const PoolFilters(sectors: ['Startup']), _web(sector: ['Startup'])),
      'experience': (const PoolFilters(experience: ['15 Yrs to 25 Yrs', '25 Yrs +']), _web(experience: ['15 Yrs to 25 Yrs', '25 Yrs +'])),
      'specialization': (const PoolFilters(specializations: ['Consulting, Advisory']), _web(functional: ['Consulting, Advisory'])),
    };
    cases.forEach((name, c) {
      test(name, () async {
        await store.applyFilters(c.$1);
        expect(calls.single.$1, EmployerEndpoints.poolSearchFilter);
        expect(sent(), c.$2);
      });
    });
  });

  test('search text alone uses the search endpoint with empty filters', () async {
    await store.search('  CHRO fintech ');
    expect(calls.single.$1, EmployerEndpoints.poolSearchFilter);
    expect(sent(), _web(search: 'CHRO fintech'));
  });

  test('search plus filters sends both, and the next pages keep them (no page flags)', () async {
    await store.search('CHRO');
    await store.applyFilters(const PoolFilters(genders: ['Female'], country: 'India'));
    expect(sent(), _web(search: 'CHRO', gender: ['Female'], country: ['India']));
    await store.loadMore();
    expect(sent(), _web(search: 'CHRO', gender: ['Female'], country: ['India'], page: 2));
    await store.loadMore();
    expect(sent(), _web(search: 'CHRO', gender: ['Female'], country: ['India'], page: 3));
    await store.refresh();
    expect(sent(), _web(search: 'CHRO', gender: ['Female'], country: ['India'], page: 1));
  });

  test('changing a filter after loading more pages resets to page 1 without the pagination flags', () async {
    await store.applyFilters(const PoolFilters(genders: ['Female']));
    await store.loadMore();
    await store.loadMore();
    await store.applyFilters(const PoolFilters(genders: ['Male']));
    expect(store.pagesLoaded, 1);
    expect(sent(), _web(gender: ['Male']));
  });

  test('removing a chip, clearing search and clearing filters return to the right endpoint', () async {
    await store.search('CHRO');
    await store.applyFilters(const PoolFilters(genders: ['Female'], sectors: ['Startup']));
    await store.removeFilter('Female');
    expect(sent(), _web(search: 'CHRO', sector: ['Startup']));
    await store.clearFilters();
    expect(sent(), _web(search: 'CHRO'));
    await store.clearSearch();
    expect(calls.last.$1, EmployerEndpoints.poolDashboard);
    expect(sent(), {'page_number': 1});
  });

  test('the badge counts filter groups, not values', () {
    expect(const PoolFilters(industries: ['A', 'B'], genders: ['Male']).activeCount, 2);
  });

  group('mock mode filters the fixture like a backend would', () {
    Map<String, dynamic> run(PoolFilters f, {String text = '', int page = 1}) => filterMockPool(_fixture(), f.toRequest(searchText: text, page: page));

    test('no filter keeps every profile', () => expect(_ids(run(const PoolFilters())), hasLength(8)));

    test('gender narrows the list and updates the total', () {
      final out = run(const PoolFilters(genders: ['Female']));
      expect(out['total_professionals'], 4);
      expect(_ids(out), hasLength(4));
    });

    test('country, city, experience, industry, sector and specialization each narrow it', () {
      expect(_ids(run(const PoolFilters(country: 'United States'))), ['2C-PR-111502']);
      expect(_ids(run(const PoolFilters(country: 'Others'))), ['2C-PR-113390']);
      expect(_ids(run(const PoolFilters(cities: ['Pune, India']))), ['2C-PR-104518']);
      expect(_ids(run(const PoolFilters(experience: ['25 Yrs +']))), ['2C-PR-111502', '2C-PR-113390']);
      expect(_ids(run(const PoolFilters(experience: ['Less than 15Yrs']))), ['2C-PR-110211', '2C-PR-114057']);
      expect(_ids(run(const PoolFilters(industries: ['Education']))), ['2C-PR-112874']);
      expect(_ids(run(const PoolFilters(sectors: ['Academia']))), ['2C-PR-109846', '2C-PR-112874']);
      expect(_ids(run(const PoolFilters(specializations: ['C suite, Board']))), ['2C-PR-107230', '2C-PR-111502']);
    });

    test('search text and filters combine; nothing matching gives an empty page', () {
      expect(_ids(run(const PoolFilters(genders: ['Female']), text: 'marketer')), ['2C-PR-114057']);
      final none = run(const PoolFilters(genders: ['Male']), text: 'marketer');
      expect(none['total_professionals'], 0);
      expect(none['final_result'], isEmpty);
    });

    test('pages of ten', () {
      final data = _fixture();
      final big = {...data, 'final_result': [for (var i = 0; i < 23; i++) ...(data['final_result'] as List).take(1)]};
      expect((filterMockPool(big, const PoolFilters().toRequest(searchText: '', page: 3))['final_result'] as List), hasLength(3));
      expect(filterMockPool(big, const PoolFilters().toRequest(searchText: '', page: 1))['total_professionals'], 23);
    });
  });
}
