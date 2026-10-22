import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/common/app_providers.dart';
import 'package:second_careers/app/employer/employer_route_registry.dart';
import 'package:second_careers/app/professional/agents/agents_routes.dart';
import 'package:second_careers/app/professional/jobs/jobs_routes.dart';
import 'package:second_careers/app/professional/learn/learn_routes.dart';
import 'package:second_careers/app/professional/profile/profile_routes.dart';
import 'package:second_careers/json/common/auth_json.dart';
import 'package:second_careers/json/professional/tour_json.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/api/api_client.dart';

import '../support/memory_role_storage.dart';
import '../support/memory_token_storage.dart';
import 'perf_fixtures.dart';

const List<String> _fontFiles = [
  'Regular',
  'Medium',
  'SemiBold',
  'Bold',
  'ExtraBold',
];
const Size kPhone = Size(390, 844);

/// Directory the reports go to (`PERF_OUT`), or null to skip writing.
String? perfOut(String file) {
  final dir = Platform.environment['PERF_OUT'];
  return dir == null || dir.isEmpty
      ? null
      : '$dir/${Platform.environment['PERF_LABEL'] ?? 'run'}_$file';
}

late AuthJson _authData;
late TourJson _tourData;

/// One-time setup (use in `setUpAll`): the app font and the JSON assets,
/// loaded outside a test's fake-async zone.
Future<void> loadFonts() async {
  _authData = await AuthJson.load();
  _tourData = await TourJson.load();
  final loader = FontLoader('Manrope');
  for (final weight in _fontFiles) {
    loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
  }
  await loader.load();
}

/// Pumps [home] under the real providers on fixture data; returns the navigator.
Future<GlobalKey<NavigatorState>> pumpApp(
  WidgetTester tester,
  UserRole role,
  Widget home,
) async {
  tester.view.physicalSize = kPhone * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final tokens = MemoryTokenStorage();
  final api = ApiClient(tokens: tokens, client: fixtureClient())..role = role;
  final navKey = GlobalKey<NavigatorState>();
  final providers = buildAppProviders(
    api: api,
    tokens: tokens,
    authData: _authData,
    tourData: _tourData,
    hasToken: true,
    role: role,
    roleStorage: MemoryRoleStorage(),
  );
  final builders = [
    buildProfileRoute,
    buildJobsRoute,
    buildLearnRoute,
    buildAgentsRoute,
    buildEmployerRoute,
  ];
  await tester.pumpWidget(
    MultiProvider(
      providers: providers,
      child: MaterialApp(
        navigatorKey: navKey,
        home: home,
        onGenerateRoute: (settings) {
          final page =
              builders
                  .map((b) => b(settings))
                  .whereType<Widget>()
                  .firstOrNull ??
              const SizedBox();
          return MaterialPageRoute<void>(
            builder: (_) => page,
            settings: settings,
          );
        },
      ),
    ),
  );
  return navKey;
}

/// The vertical scrollable the user can reach right now.
Finder visibleScroll() => find
    .byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical)
    .hitTestable()
    .first;
