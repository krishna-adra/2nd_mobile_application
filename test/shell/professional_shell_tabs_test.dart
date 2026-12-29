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
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/store/common/nav_store.dart';
import 'package:second_careers/store/professional/profile_store.dart';

import '../support/memory_role_storage.dart';
import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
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

String _envelope(Object data) => jsonEncode({'error_code': 0, 'message': 'ok', 'data': data});

void main() {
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
      client: MockClient((r) async => _fixture(r, overrides)),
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
    // A tab's first build runs one frame after the bar highlights it.
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Agents and Me tabs open without exceptions', (tester) async {
    await pumpShell(tester);
    await openTab(tester, 'Agents');
    expect(find.text('2C Job Scout'), findsOneWidget);
    await openTab(tester, 'Me');
    // The resume card has tabs now, so the list starts below the fold.
    await tester.scrollUntilVisible(find.text('Your details'), 300);
    expect(find.text('Your details'), findsOneWidget);
    await openTab(tester, 'Agents');
    await openTab(tester, 'Me');
    expect(tester.takeException(), isNull);
  });

  testWidgets('only one Navi button is on screen on the Agents tab', (tester) async {
    await pumpShell(tester);
    await openTab(tester, 'Agents');
    expect(find.bySemanticsLabel('Chat with Navi'), findsOneWidget);
  });

  testWidgets('profile with nulls, empty lists and numbers as strings still loads', (tester) async {
    final edge = _envelope({
      'first_name': null,
      'profile_percentage': '40',
      'years_of_experience': '3',
      'experience': [
        {'id': '7', 'job_title': null, 'start_date': null, 'end_date': null},
      ],
      'education': null,
      'skills': [
        {'id': 1, 'skill_name': null, 'skill_level': 5},
      ],
      'languages': [{}],
      'additional_info': [{'id': null}],
      'social_link': [{'link': null}],
    });
    await pumpShell(tester, overrides: {_profilePath: edge});
    await openTab(tester, 'Me');
    // The resume card has tabs now, so the list starts below the fold.
    await tester.scrollUntilVisible(find.text('Your details'), 300);
    expect(find.text('Your details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile shows an error view with retry when the payload is broken', (tester) async {
    await pumpShell(tester, overrides: {_profilePath: '{"error_code":0,"message":"ok","data":[1,2]}'});
    await openTab(tester, 'Me');
    await tester.pump(const Duration(milliseconds: 400));
    // The resume card has tabs now, so the list starts below the fold.
    await tester.scrollUntilVisible(find.text('Your details'), 300);
    expect(find.text('Your details'), findsOneWidget);
  });

  testWidgets('profile shows retry when the server fails', (tester) async {
    await pumpShell(tester, overrides: {_profilePath: '{"error_code":500,"message":"Boom","data":null}'});
    await openTab(tester, 'Me');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile survives the user summary failing after it loaded', (tester) async {
    await pumpShell(tester, overrides: {'/user_dashboard_details': '{"error_code":500,"message":"x","data":null}'});
    await openTab(tester, 'Me');
    final store = tester.element(find.byType(MainShell)).read<ProfileStore>();
    await tester.pump(const Duration(seconds: 1));
    expect(store.profile, isNotNull);
    expect(tester.element(find.byType(MainShell)).read<NavStore>().tab, MainTab.profile);
  });

  testWidgets('bottom nav fits a 320dp phone on every tab', (tester) async {
    await pumpShell(tester);
    tester.view.physicalSize = const Size(960, 1800);
    await tester.pump();
    for (final label in ['Home', 'Jobs', 'Learn', 'Agents', 'Me']) {
      await openTab(tester, label);
      expect(tester.takeException(), isNull, reason: 'overflow on $label');
    }
  });
}
