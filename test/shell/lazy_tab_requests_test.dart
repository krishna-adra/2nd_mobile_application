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
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/store/common/nav_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';
import 'package:second_careers/services/api/api_endpoints.dart';

import '../support/memory_role_storage.dart';
import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
final List<String> _paths = [];
const String _profilePath = '/professional_profile_dashboard';

/// Serves `assets/mock/<endpoint>.json`; [overrides] replaces a body by path.
http.Response _fixture(http.BaseRequest request, Map<String, String> overrides) {
  final path = request.url.path;
  final body = overrides[path];
  if (body != null) return http.Response(body, 200);
  final file = File('assets/mock$path.json');
  if (file.existsSync()) return http.Response(file.readAsStringSync(), 200);
  return http.Response('{"error_code":0,"message":"ok","data":{}}', 200);
}


void main() {
  setUp(_paths.clear);
  late AuthJson authData;
  late TourJson tourData;

  setUpAll(() async {
    authData = await AuthJson.load();
    tourData = await TourJson.load();
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  Future<void> pumpShell(WidgetTester tester, {Map<String, String> overrides = const {}}) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final tokens = MemoryTokenStorage();
    final api = ApiClient(
      tokens: tokens,
      client: MockClient((r) async {
        _paths.add(r.url.path);
        return _fixture(r, overrides);
      }),
    );
    final providers = buildAppProviders(
      api: api,
      tokens: tokens,
      authData: authData,
      tourData: tourData,
      hasToken: true,
      roleStorage: MemoryRoleStorage(),
    );
    await tester.pumpWidget(MultiProvider(providers: providers, child: const MaterialApp(home: MainShell())));
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  int count(String path) => _paths.where((p) => p == path).length;

  testWidgets('nothing for Jobs, Learn, Agents or Me fires at start', (tester) async {
    await pumpShell(tester);
    await tester.pump(const Duration(seconds: 1));
    for (final path in [ApiEndpoints.professionalDashboard, ApiEndpoints.professionalRecommended, ApiEndpoints.professionalAppliedJobs, ApiEndpoints.professionalSavedJobs, _profilePath]) {
      expect(count(path), 0, reason: path);
    }
  });

  testWidgets('opening Jobs loads All once; sub-tabs load lazily; a revisit starts again from All', (tester) async {
    await pumpShell(tester);
    await openTab(tester, 'Jobs');
    expect(count(ApiEndpoints.professionalDashboard), 1);
    expect(count(ApiEndpoints.professionalRecommended), 0);
    expect(count(ApiEndpoints.professionalAppliedJobs), 0);
    expect(count(ApiEndpoints.professionalSavedJobs), 0);
    await openTab(tester, 'Applied');
    expect(count(ApiEndpoints.professionalAppliedJobs), 1);
    expect(count(ApiEndpoints.professionalSavedJobs), 0);
    await openTab(tester, 'Saved');
    await openTab(tester, 'Applied');
    await openTab(tester, 'Home');
    await openTab(tester, 'Jobs');
    expect(count(ApiEndpoints.professionalDashboard), 2);
    expect(count(ApiEndpoints.professionalAppliedJobs), 1);
    expect(count(ApiEndpoints.professionalSavedJobs), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Me loads its profile once on first visit and again on each return', (tester) async {
    await pumpShell(tester);
    await openTab(tester, 'Me');
    expect(count(_profilePath), 1);
    await openTab(tester, 'Home');
    await openTab(tester, 'Me');
    expect(count(_profilePath), 2);
  });

  testWidgets('Home loads once at start and again each time it is selected after another tab', (tester) async {
    await pumpShell(tester);
    await tester.pump(const Duration(seconds: 1));
    final homeCalls = count(ApiEndpoints.professionalUpdatedHome);
    expect(homeCalls, 1);
    await openTab(tester, 'Learn');
    await openTab(tester, 'Home');
    expect(count(ApiEndpoints.professionalUpdatedHome), homeCalls + 1);
  });

  testWidgets('selecting Jobs again after Applied shows All jobs', (tester) async {
    await pumpShell(tester);
    await openTab(tester, 'Jobs');
    await openTab(tester, 'Applied');
    final nav = Provider.of<NavStore>(tester.element(find.byType(MainShell)), listen: false);
    expect(nav.jobsSubTab, JobsTab.applied.index);
    await openTab(tester, 'Home');
    expect(nav.jobsSubTab, 0);
    await openTab(tester, 'Jobs');
    expect(nav.jobsSubTab, 0);
    expect(nav.tab, MainTab.jobs);
    expect(tester.takeException(), isNull);
  });
}
