// README screenshot generator. Not part of `flutter test` (lives outside test/).
//   flutter test tool/screenshots/screenshots_test.dart
// Renders the real app headlessly on the offline mock fixtures and writes
// PNGs to docs/screenshots/. Network images cannot load in the test binding,
// so avatars/logos/thumbnails show the app's own placeholders.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/app.dart';
import 'package:second_careers/app/common/app_providers.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/professional/agents/agents_routes.dart';
import 'package:second_careers/json/common/auth_json.dart';
import 'package:second_careers/json/professional/tour_json.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/models/employer/applicant_route_args.dart';
import 'package:second_careers/models/professional/scout_past_search.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_response.dart';
import 'package:second_careers/store/common/nav_store.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/json/professional/resume_builder_json.dart';
import 'package:second_careers/json/professional/agents_json.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';

import '../../test/support/memory_role_storage.dart';
import '../../test/support/memory_token_storage.dart';

const _fontWeights = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
const _outDir = 'docs/screenshots';

final Map<String, String> _secure = {};
late AuthJson _authData;
late TourJson _tourData;

void _fakeSecureStorage() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async {
      final args = (call.arguments as Map?) ?? const {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return _secure[key];
        case 'write':
          _secure[key!] = args['value'] as String;
          return null;
        case 'delete':
          _secure.remove(key);
          return null;
        case 'readAll':
          return Map<String, String>.from(_secure);
        case 'containsKey':
          return _secure.containsKey(key);
        default:
          return null;
      }
    },
  );
}

/// Permissions report "granted" so no notification/permission prompt shows.
void _fakePermissions() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (call) async => switch (call.method) {
      'checkPermissionStatus' || 'checkServiceStatus' => 1,
      'requestPermissions' => <int, int>{},
      _ => false,
    },
  );
}

Future<void> _loadFonts() async {
  final manrope = FontLoader('Manrope');
  for (final w in _fontWeights) {
    manrope.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$w.ttf'));
  }
  await manrope.load();

  final root = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.path;
  final candidates = [
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.ttf',
  ];
  for (final path in candidates) {
    final f = File(path);
    if (f.existsSync()) {
      final icons = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      await icons.load();
      return;
    }
  }
  stderr.writeln('WARNING: MaterialIcons font not found; icons may be boxes.');
}

Future<void> _settle(WidgetTester tester, {int rounds = 40}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// The mock fixtures, plus the few answers the fixtures do not carry: the
/// Navi agent (a hosted service) and the Free plan of an employer.
class _ShotApi extends ApiClient {
  _ShotApi({required super.tokens, this.freePlan = false});
  final bool freePlan;

  static ApiResponse _ok200(Object? data) =>
      ApiResponse(errorCode: 200, message: 'ok', data: data);

  ApiResponse? _special(String path) {
    final name = Uri.tryParse(path)?.path ?? path;
    if (freePlan && name == '/get_checkout_status') {
      return _ok200({
        'country': 'India',
        'email_id': 'priya.nair@northwind.example',
        'is_cancelled': 'N',
        'is_trial_started': 'N',
        'no_of_jobs': 1,
        'payment_currency': 'INR',
        'payment_status': 'active',
        'product_plan': 'Free',
        'remaining_days': 365,
        'years_of_subcription': 1,
      });
    }
    if (name == '/resume_builder_agent') {
      return _ok200({
        'session_id': 'demo',
        'needs_start': false,
        'messages': [
          {
            'role': 'assistant',
            'content':
                "Hi Vetrivel, I'm Navi. I'll help you build a polished resume in a short chat. "
                    "Let's start with your key roles. Which role would you like to highlight first?",
            'input': {
              'type': 'choices',
              'options': ['Chief Operating Officer', 'VP, Operations', 'Something else'],
            },
          },
        ],
        'profile': {'first_name': 'Vetrivel', 'last_name': 'P'},
        'profile_percentage': 53,
        'percentage_missing': [
          {'label': 'About', 'points': 10},
          {'label': 'Skills', 'points': 8},
        ],
        'missing_sections': ['Skills'],
        'unconfirmed_count': 0,
        'progress': {
          'steps': ['Key roles', 'Education', 'Skills'],
          'current': 0,
          'detail': 'Role 1 of 3',
        },
      });
    }
    if (name == '/resume_agent/private_details') {
      return _ok200({
        'notice_period': '30 days',
        'pay_min': 3500000,
        'pay_max': 4500000,
        'currency': 'INR',
        'period': 'Year',
      });
    }
    return null;
  }

  /// The account summary says "Premium"; on the Free plan it says "Free".
  Future<ApiResponse> _asFree(Future<ApiResponse> real) async {
    final res = await real;
    final data = res.data;
    if (data is Map && data['user_details'] is List) {
      final users = (data['user_details'] as List)
          .map((u) => u is Map ? <String, dynamic>{...Map<String, dynamic>.from(u), 'pricing_category': 'Free'} : u)
          .toList();
      return ApiResponse(
          errorCode: res.errorCode,
          message: res.message,
          data: <String, dynamic>{...Map<String, dynamic>.from(data), 'user_details': users});
    }
    return res;
  }

  @override
  Future<ApiResponse> get(String path,
      {Map<String, dynamic>? query, Map<String, String>? authHeaders}) async {
    final special = _special(path);
    if (special != null) return special;
    final real = super.get(path, query: query, authHeaders: authHeaders);
    return freePlan && path == '/user_dashboard_details' ? _asFree(real) : real;
  }

  @override
  Future<ApiResponse> post(String path,
      {Map<String, dynamic>? body, Map<String, String>? authHeaders}) async {
    final special = _special(path);
    if (special != null) return special;
    final real = super.post(path, body: body, authHeaders: authHeaders);
    return freePlan && path == '/user_dashboard_details' ? _asFree(real) : real;
  }
}

class _Shot {
  _Shot(this.tester);
  final WidgetTester tester;
  final GlobalKey boundary = GlobalKey();
  final navKey = GlobalKey<NavigatorState>();
  BuildContext get ctx => navKey.currentContext!;
  NavigatorState get nav => navKey.currentState!;

  Future<void> start({required UserRole role, required bool signedIn, bool freePlan = false}) async {
    _secure.clear();
    final tokens = MemoryTokenStorage();
    if (signedIn) await tokens.save('mock-token', role: role);
    final api = _ShotApi(tokens: tokens, freePlan: freePlan)..role = role;
    final authData = _authData;
    final tourData = _tourData;
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MultiProvider(
          providers: buildAppProviders(
            api: api,
            tokens: tokens,
            authData: authData,
            tourData: tourData,
            hasToken: signedIn,
            role: role,
            roleStorage: MemoryRoleStorage()..stored = role,
          ),
          child: SecondCareersApp(authData: authData, navigatorKey: navKey),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> go(String route, {Object? args}) async {
    unawaited(nav.pushReplacementNamed(route, arguments: args));
    await _settle(tester);
  }

  Future<void> save(String name) async {
    await _settle(tester, rounds: 4);
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await render.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    });
    final file = File('$_outDir/$name.png')..createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
    stdout.writeln('wrote ${file.path} (${bytes.length ~/ 1024} KB)');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    var env = File('.env').readAsStringSync();
    env = env.replaceAll(RegExp(r'^USE_MOCK=.*$', multiLine: true), 'USE_MOCK=true');
    dotenv.loadFromString(envString: env);
    _fakeSecureStorage();
    _fakePermissions();
    // Large JSON assets are decoded on an isolate; warming the bundle cache up
    // front keeps screens from sitting on their loading skeletons.
    for (final dir in ['assets/json', 'assets/mock']) {
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>()) {
        if (f.path.endsWith('.json')) {
          await rootBundle.loadString(f.path.replaceAll(r'\', '/'));
        }
      }
    }
    await ResumeBuilderJson.load();
    await AgentsJson.load();
    _authData = await AuthJson.load();
    _tourData = await TourJson.load();
    await _loadFonts();
  });

  void shot(
    String name,
    Future<void> Function(_Shot s) body, {
    UserRole role = UserRole.professional,
    bool signedIn = true,
    bool freePlan = false,
  }) {
    testWidgets(name, (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final s = _Shot(tester);
      await s.start(role: role, signedIn: signedIn, freePlan: freePlan);
      await body(s);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  Future<void> tab(_Shot s, MainTab t, {int? jobsSubTab}) async {
    s.ctx.read<NavStore>().select(t, jobsSubTab: jobsSubTab);
    await s.go(AppRoutes.home);
  }

  shot('professional-login', (s) async {
    await s.go(AppRoutes.login);
    await s.save('professional-login');
  }, signedIn: false);

  shot('professional-home', (s) async {
    await tab(s, MainTab.home);
    await s.save('professional-home');
  });

  shot('professional-jobs', (s) async {
    await tab(s, MainTab.jobs);
    await s.save('professional-jobs');
  });

  shot('professional-job-detail', (s) async {
    await s.go('/job-detail', args: 101);
    await s.save('professional-job-detail');
  });

  shot('professional-learn', (s) async {
    await tab(s, MainTab.learn);
    await s.save('professional-learn');
  });

  shot('professional-agents', (s) async {
    await tab(s, MainTab.agents);
    await s.save('professional-agents');
  });

  shot('professional-job-scout-results', (s) async {
    final raw = jsonDecode(File('assets/mock/get_job_scout_results.json').readAsStringSync()) as Map<String, dynamic>;
    final day = ((raw['data'] as Map)['days'] as List).first as Map<String, dynamic>;
    final search = ScoutPastSearch.fromJson((day['searches'] as List).first as Map<String, dynamic>).onDate(day['date'] as String);
    await s.go(AgentsRoutes.searchResults, args: search);
    await s.save('professional-job-scout-results');
  });

  shot('professional-resume-builder', (s) async {
    await s.go(AgentsRoutes.resumeBuilder);
    await s.save('professional-resume-builder');
  });

  shot('professional-profile', (s) async {
    await tab(s, MainTab.profile);
    await s.save('professional-profile');
  });

  shot('professional-private-details', (s) async {
    await s.go(AgentsRoutes.resumePrivateDetails);
    await s.save('professional-private-details');
  });

  const emp = UserRole.employer;

  shot('employer-login', (s) async {
    await s.go(EmployerRoutes.signupAccount);
    await s.save('employer-login');
  }, role: emp, signedIn: false);

  Future<void> eTab(_Shot s, EmployerTab t) async {
    s.ctx.read<EmployerNavStore>().select(t);
    await s.go(EmployerRoutes.home);
  }

  shot('employer-home', (s) async {
    await eTab(s, EmployerTab.home);
    await s.save('employer-home');
  }, role: emp);

  shot('employer-post-job', (s) async {
    await s.go(EmployerRoutes.postJob);
    // Dismiss the "Continue your draft?" sheet to show the start step itself.
    await s.tester.tap(find.text('Start a new job'));
    await _settle(s.tester, rounds: 10);
    await s.save('employer-post-job');
  }, role: emp);

  shot('employer-applicants', (s) async {
    await eTab(s, EmployerTab.applicants);
    await s.save('employer-applicants');
  }, role: emp);

  shot('employer-applicant-locked', (s) async {
    unawaited(s.ctx.read<UserStore>().load());
    await _settle(s.tester, rounds: 8);
    await s.go(EmployerRoutes.applicantDetail,
        args: const ApplicantDetailArgs(jobId: '301', professionalId: '1'));
    await s.save('employer-applicant-locked');
  }, role: emp, freePlan: true);

  shot('employer-pool', (s) async {
    await eTab(s, EmployerTab.pool);
    await s.save('employer-pool');
  }, role: emp);

  shot('employer-pricing', (s) async {
    await s.go(EmployerRoutes.pricing);
    await s.tester.tap(find.text('Free').first);
    await _settle(s.tester, rounds: 6);
    await s.save('employer-pricing');
  }, role: emp, freePlan: true);

  shot('employer-profile', (s) async {
    await eTab(s, EmployerTab.profile);
    await s.save('employer-profile');
  }, role: emp);
}
