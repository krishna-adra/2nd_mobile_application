import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/employer/pool_filters.dart';
import 'package:second_careers/models/employer/pool_professional.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';
import 'package:second_careers/store/employer/pool_candidate_store.dart';

import '../support/memory_token_storage.dart';

/// Records the calls and answers each path with a canned envelope.
class _Backend {
  _Backend(this.responses);

  final Map<String, Object?> responses;
  final List<(String, Map<String, dynamic>)> calls = [];

  ApiClient get client => ApiClient(
        tokens: MemoryTokenStorage(),
        client: MockClient((request) async {
          final body = request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>;
          calls.add((request.url.path, body));
          final data = responses[request.url.path];
          if (data is String) return http.Response(jsonEncode({'error_code': 1, 'message': data, 'data': null}), 200);
          return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': data ?? {}}), 200);
        }),
      );

  Iterable<Map<String, dynamic>> bodiesOf(String path) => calls.where((c) => c.$1 == path).map((c) => c.$2);
}

Map<String, Object?> _fullPage({int total = 25}) => {
      'total_professionals': total,
      'final_result': [
        for (var i = 0; i < 10; i++) {'professional_id': '2C-PR-$i', 'yrs_of_experience': 20},
      ],
    };

Map<String, Object?> _page({int total = 25}) => {
      'total_professionals': total,
      'final_result': [
        {'professional_id': '2C-PR-104518', 'yrs_of_experience': 22},
      ],
    };

void main() {
  group('EmployerPoolStore', () {
    test('loads page 1 from the plain pool endpoint', () async {
      final backend = _Backend({EmployerEndpoints.poolDashboard: _page()});
      final store = EmployerPoolStore(EmployerPoolService(backend.client));
      await store.load();
      expect(store.professionals.single.professionalId, '2C-PR-104518');
      expect(store.total, 25);
      expect(store.hasLoaded, isTrue);
      expect(backend.bodiesOf(EmployerEndpoints.poolDashboard).single, {'page_number': 1});
    });

    test('a search goes to the filter endpoint with the filters and text', () async {
      final backend = _Backend({EmployerEndpoints.poolDashboard: _page(), EmployerEndpoints.poolSearchFilter: _page(total: 1)});
      final store = EmployerPoolStore(EmployerPoolService(backend.client));
      await store.applyFilters(const PoolFilters(industries: ['Finance']));
      await store.search('CHRO');
      final body = backend.bodiesOf(EmployerEndpoints.poolSearchFilter).last;
      expect(body['search_text'], 'CHRO');
      expect(body['industry_sector'], ['Finance']);
      expect(body['page_number'], 1);
      expect(store.hasQuery, isTrue);
      expect(store.total, 1);
    });

    test('the next page keeps the search and goes to page_number + 1 without first-page flags', () async {
      final backend = _Backend({EmployerEndpoints.poolSearchFilter: _fullPage(total: 25)});
      final store = EmployerPoolStore(EmployerPoolService(backend.client));
      await store.search('CFO');
      await store.loadMore();
      final bodies = backend.bodiesOf(EmployerEndpoints.poolSearchFilter).toList();
      expect(bodies[0]['page_number'], 1);
      expect(bodies[0]['flag'], '');
      expect(bodies[1]['page_number'], 2);
      expect(bodies[1]['search_text'], 'CFO');
      expect(bodies[1]['flag'], '');
      expect(bodies[1]['pagination_flag'], '');
    });

    test('clearing the filters and search returns to the plain endpoint', () async {
      final backend = _Backend({EmployerEndpoints.poolDashboard: _page(), EmployerEndpoints.poolSearchFilter: _page()});
      final store = EmployerPoolStore(EmployerPoolService(backend.client));
      await store.search('CFO');
      await store.clearSearch();
      expect(store.hasQuery, isFalse);
      expect(backend.bodiesOf(EmployerEndpoints.poolDashboard), hasLength(1));
    });

    test('keeps the server message when loading fails', () async {
      final backend = _Backend({EmployerEndpoints.poolDashboard: 'Pool is unavailable'});
      final store = EmployerPoolStore(EmployerPoolService(backend.client));
      await store.load();
      expect(store.error, 'Pool is unavailable');
      expect(store.professionals, isEmpty);
    });
  });

  group('PoolCandidateStore', () {
    const summary = PoolProfessional(professionalId: '2C-PR-104518', location: 'Pune, India');

    test('opening a profile merges the full sections into the summary', () async {
      final backend = _Backend({
        EmployerEndpoints.poolCandidateDetail: {
          'about': 'Long about',
          'education': [
            {'degree_level': 'MBA'},
          ],
        },
      });
      final store = PoolCandidateStore(EmployerPoolService(backend.client));
      await store.open(summary);
      expect(store.professional?.location, 'Pune, India');
      expect(store.professional?.about, 'Long about');
      expect(store.professional?.education.single.degreeLevel, 'MBA');
      expect(backend.bodiesOf(EmployerEndpoints.poolCandidateDetail).single, {'professional_id': '2C-PR-104518'});
    });

    test('invite sends the numeric id and the pool source', () async {
      final backend = _Backend({});
      final store = PoolCandidateStore(EmployerPoolService(backend.client));
      expect(await store.invite(professional: summary, jobId: '301', message: 'Join us'), isNull);
      expect(backend.bodiesOf(EmployerEndpoints.inviteToApply).single, {
        'professional_id': '104518',
        'job_id': 301,
        'employer_feedback': 'Join us',
        'invite_from': 'pool_page',
      });
    });

    test('invite without a job is stopped by the validator', () async {
      final backend = _Backend({});
      final store = PoolCandidateStore(EmployerPoolService(backend.client));
      expect(await store.invite(professional: summary, jobId: null, message: ''), 'Job ID is required');
      expect(backend.calls, isEmpty);
    });

    test('share link comes from the public link endpoint', () async {
      final backend = _Backend({EmployerEndpoints.publicProfileLink: {'public_url': 'https://app.example/pool/2C-PR-104518'}});
      final store = PoolCandidateStore(EmployerPoolService(backend.client));
      expect(await store.shareLink(summary), 'https://app.example/pool/2C-PR-104518');
      expect(backend.bodiesOf(EmployerEndpoints.publicProfileLink).single, {'professional_id': '104518'});
    });
  });

  group('EmployerProfileStore', () {
    final profile = {
      'company_name': 'Northwind Labs',
      'city': 'Pune',
      'country': 'India',
      'hiring_team': [
        {'user_id': 1, 'first_name': 'Priya', 'role_name': 'OWNER'},
      ],
    };

    test('loads the profile once', () async {
      final backend = _Backend({EmployerEndpoints.profileDashboard: profile});
      final store = EmployerProfileStore(EmployerProfileService(backend.client));
      await store.load();
      await store.load();
      expect(store.profile?.companyName, 'Northwind Labs');
      expect(backend.calls.where((c) => c.$1 == EmployerEndpoints.profileDashboard), hasLength(1));
    });

    test('saving details posts the saved city and country and reloads', () async {
      final backend = _Backend({EmployerEndpoints.profileDashboard: profile});
      final store = EmployerProfileStore(EmployerProfileService(backend.client));
      await store.load();
      expect(await store.saveOrganisation(orgType: 'Non-Profit', sector: 'Finance', website: 'a.example'), isNull);
      expect(backend.bodiesOf(EmployerEndpoints.updateCompanyDetails).single, {
        'org_type': 'Non-Profit',
        'sector': 'Finance',
        'city': 'Pune',
        'country': 'India',
        'website_url': 'a.example',
      });
      expect(backend.calls.where((c) => c.$1 == EmployerEndpoints.profileDashboard), hasLength(2));
    });

    test('a blank description never reaches the server', () async {
      final backend = _Backend({});
      final store = EmployerProfileStore(EmployerProfileService(backend.client));
      expect(await store.saveDescription('  '), 'Organization description is required');
      expect(backend.calls, isEmpty);
    });

    test('the owner is updated through the hiring team endpoint', () async {
      final backend = _Backend({EmployerEndpoints.profileDashboard: profile});
      final store = EmployerProfileStore(EmployerProfileService(backend.client));
      await store.updateMember({'user_id': 1}, isOwner: true);
      await store.updateMember({'user_id': 2}, isOwner: false);
      expect(backend.bodiesOf(EmployerEndpoints.updateHiringTeamDetails), hasLength(1));
      expect(backend.bodiesOf(EmployerEndpoints.updateTeamMember), hasLength(1));
    });

    test('deleting sends sub_user_id', () async {
      final backend = _Backend({EmployerEndpoints.profileDashboard: profile});
      final store = EmployerProfileStore(EmployerProfileService(backend.client));
      expect(await store.deleteMember('502'), isNull);
      expect(backend.bodiesOf(EmployerEndpoints.deleteTeamMember).single, {'sub_user_id': 502});
    });

    test('a server failure comes back as the message', () async {
      final backend = _Backend({EmployerEndpoints.addTeamMember: 'Email already exists'});
      final store = EmployerProfileStore(EmployerProfileService(backend.client));
      expect(await store.addMember({'email_id': 'a@b.example'}), 'Email already exists');
    });
  });
}
