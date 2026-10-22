import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/common/app_providers.dart';
import 'package:second_careers/app/professional/shell/main_shell.dart';
import 'package:second_careers/json/common/auth_json.dart';
import 'package:second_careers/json/professional/tour_json.dart';
import 'package:second_careers/models/professional/job_filters.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/store/professional/jobs_store.dart';

import '../support/memory_role_storage.dart';
import '../support/memory_token_storage.dart';

const List<String> _fontFiles = [
  'Regular',
  'Medium',
  'SemiBold',
  'Bold',
  'ExtraBold',
];
const Duration _settle = Duration(milliseconds: 400);

void main() {
  final calls = <(String, String)>[];
  late AuthJson authData;
  late TourJson tourData;

  setUpAll(() async {
    authData = await AuthJson.load();
    tourData = await TourJson.load();
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(
        rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(calls.clear);

  Future<http.Response> reply(http.Request r) async {
    calls.add((r.url.path, r.body));
    final file = File('assets/mock${r.url.path}.json');
    return http.Response(
      file.existsSync()
          ? file.readAsStringSync()
          : jsonEncode({'error_code': 0, 'message': 'ok', 'data': {}}),
      200,
    );
  }

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final tokens = MemoryTokenStorage();
    final api = ApiClient(tokens: tokens, client: MockClient(reply));
    final providers = buildAppProviders(
      api: api,
      tokens: tokens,
      authData: authData,
      tourData: tourData,
      hasToken: true,
      roleStorage: MemoryRoleStorage(),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: providers,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pump(_settle);
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pump(_settle);
    await tester.pump(_settle);
  }

  List<(String, String)> to(String path) => [
    for (final c in calls)
      if (c.$1 == path) c,
  ];

  JobsStore jobsStore(WidgetTester tester) => Provider.of<JobsStore>(
    tester.element(find.byType(MainShell)),
    listen: false,
  );

  testWidgets(
    'Jobs: filter, leave, return: All jobs reloads with the default payload',
    (tester) async {
      await pumpShell(tester);
      await openTab(tester, 'Jobs');
      final first = to(ApiEndpoints.professionalDashboard);
      expect(first, hasLength(1));
      final store = jobsStore(tester);

      await store.applyFilters(const JobFilters(sectors: ['Finance']));
      await tester.pump(_settle);
      expect(store.filters.isEmpty, isFalse);
      final filtered = calls.length;

      await openTab(tester, 'Home');
      await openTab(tester, 'Jobs');

      expect(store.filters.isEmpty, isTrue);
      expect(store.listOf(JobsTab.all).searchText, isEmpty);
      final after = calls
          .sublist(filtered)
          .where((c) => c.$1 == ApiEndpoints.professionalDashboard)
          .toList();
      expect(after, hasLength(1));
      expect(after.single.$2, first.single.$2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Jobs: other sub-tabs are cleared on return and reload when opened',
    (tester) async {
      await pumpShell(tester);
      await openTab(tester, 'Jobs');
      await openTab(tester, 'Applied');
      expect(to(ApiEndpoints.professionalAppliedJobs), hasLength(1));
      await openTab(tester, 'Home');
      await openTab(tester, 'Jobs');
      expect(jobsStore(tester).listOf(JobsTab.applied).hasLoaded, isFalse);
      expect(to(ApiEndpoints.professionalAppliedJobs), hasLength(1));
      await openTab(tester, 'Applied');
      expect(to(ApiEndpoints.professionalAppliedJobs), hasLength(2));
    },
  );
}
