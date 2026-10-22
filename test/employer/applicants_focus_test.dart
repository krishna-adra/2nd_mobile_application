import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/shell/employer_shell.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/applicants_service.dart';
import 'package:second_careers/services/professional/chatbot_service.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/professional/chatbot_store.dart';
import 'package:second_careers/store/employer/applicants_store.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';

import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];

/// Closed jobs list: the job asked for is the second one, not the first.
Map<String, Object?> _dashboardFor(Map<String, dynamic> body) {
  final isOpen = body['job_status'] == 'Opened';
  final jobs = isOpen
      ? [
          {'id': 1, 'job_title': 'CFO', 'job_status': 'opened'},
        ]
      : [
          {'id': 7, 'job_title': 'Legal Head', 'job_status': 'closed'},
          {'id': 9, 'job_title': 'Ops Director', 'job_status': 'closed'},
        ];
  return {
    'job_id': body['job_id'],
    'job_list': jobs,
    'candidates_short_desc': [
      {'professional_id': '${body['job_id']}0', 'first_name': 'Amy', 'last_name': 'Lee'},
    ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Map<String, dynamic>> dashboardCalls;
  late List<http.Request> dashboardRequests;
  late ApiClient api;

  setUp(() {
    dashboardCalls = [];
    dashboardRequests = [];
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>;
        var data = <String, Object?>{};
        if (request.url.path == EmployerEndpoints.applicantsDashboard) {
          dashboardCalls.add(body);
          dashboardRequests.add(request);
          data = _dashboardFor(body);
        }
        return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': data}), 200);
      }),
    );
  });

  group('ApplicantsStore.openJob', () {
    test('makes exactly the web call: POST /candidates_dashboard_view with job_id and job_status', () async {
      final store = ApplicantsStore(ApplicantsService(api));
      await store.openJob(jobId: '9', status: 'Paused');
      final request = dashboardRequests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/candidates_dashboard_view');
      expect(request.url.query, isEmpty);
      expect(jsonDecode(request.body), {'job_id': 9, 'job_status': 'Paused'});
    });

    test('HomeJobStatus reads any spelling the list may send', () {
      expect(HomeJobStatus.fromApi('Closed'), HomeJobStatus.closed);
      expect(HomeJobStatus.fromApi('Open'), HomeJobStatus.opened);
    });

    test('a Closed job is loaded by its id with the Closed status and selected', () async {
      final store = ApplicantsStore(ApplicantsService(api));
      await store.openJob(jobId: '9', status: 'closed');
      expect(dashboardCalls.single, {'job_id': 9, 'job_status': 'Closed'});
      expect(store.jobStatus, 'Closed');
      expect(store.job?.id, '9');
      expect(store.jobs.map((j) => j.id), contains('9'));
      expect(store.visible.single.professionalId, '90');
    });

    test('Open and opened both mean the default Open filter', () async {
      expect(jobStatusLabel('opened'), 'Open');
      expect(jobStatusLabel('Open'), 'Open');
      expect(jobStatusLabel(''), 'Open');
      expect(jobStatusLabel('paused'), 'Paused');
      final store = ApplicantsStore(ApplicantsService(api));
      await store.openJob(jobId: '1', status: 'opened');
      expect(dashboardCalls.single, {'job_id': 1, 'job_status': 'Opened'});
    });

    test('replaces a load already running for the default list', () async {
      final store = ApplicantsStore(ApplicantsService(api));
      final first = store.load();
      await store.openJob(jobId: '9', status: 'Closed');
      await first;
      expect(store.job?.id, '9');
      expect(store.jobStatus, 'Closed');
    });
  });

  group('Employer shell', () {
    late EmployerNavStore nav;
    late ApplicantsStore applicants;

    setUpAll(() async {
      final loader = FontLoader('Manrope');
      for (final weight in _fontFiles) {
        loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
      }
      await loader.load();
    });

    Future<void> pumpShell(WidgetTester tester) async {
      nav = EmployerNavStore();
      applicants = ApplicantsStore(ApplicantsService(api));
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
            ChangeNotifierProvider.value(value: nav),
            ChangeNotifierProvider.value(value: applicants),
            ChangeNotifierProvider(create: (_) => ChatbotStore(ChatbotService(api))),
            ChangeNotifierProvider(create: (_) => EmployerHomeStore(EmployerHomeService(api))),
            ChangeNotifierProvider(create: (_) => EmployerPoolStore(EmployerPoolService(api))),
            ChangeNotifierProvider(create: (_) => EmployerProfileStore(EmployerProfileService(api))),
          ],
          child: const MaterialApp(home: EmployerShell()),
        ),
      );
      await tester.pump();
    }

    testWidgets('View applicants on a Closed job opens that job on the Applicants tab', (tester) async {
      await pumpShell(tester);
      nav.openApplicantsFor(jobId: '9', status: 'Closed');
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(nav.tab, EmployerTab.applicants);
      expect(nav.applicantsJob, isNull, reason: 'the request is taken once');
      expect(dashboardCalls.where((c) => c['job_id'] == 9 && c['job_status'] == 'Closed'), hasLength(1));
      expect(dashboardCalls.where((c) => c['job_id'] == ''), isEmpty, reason: 'the default list is not loaded first');
      expect(applicants.job?.id, '9');
      expect(find.text('Ops Director'), findsOneWidget);
      expect(find.text('Closed'), findsWidgets);
    });

    testWidgets('a second tap while the tab is already open switches the job', (tester) async {
      await pumpShell(tester);
      nav.openApplicantsFor(jobId: '9', status: 'Closed');
      await tester.pump();
      await tester.pump();
      await tester.pump();

      nav.openApplicantsFor(jobId: '7', status: 'Closed');
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(applicants.job?.id, '7');
    });
  });
}
