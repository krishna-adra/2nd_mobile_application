import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/home/employer_home_screen.dart';
import 'package:second_careers/components/common/nav/app_top_bar.dart';
import 'package:second_careers/components/employer/home/home_job_card.dart';
import 'package:second_careers/components/employer/nav/employer_top_bar.dart';
import 'package:second_careers/json/employer/employer_home_json.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';

import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
const Size _phone = Size(390, 844);

String _user({String plan = 'Premium', String payment = 'Active'}) => jsonEncode({
      'error_code': 0,
      'message': 'ok',
      'data': {
        'notification_count': 3,
        'user_details': [
          {
            'first_name': 'Priya',
            'last_name': 'Nair',
            'email_id': 'priya.nair@northwind.example',
            'pricing_category': plan,
            'payment_status': payment,
            'user_role': 'employer',
            'company_name': 'Northwind Labs',
            'remaining_days': 120,
          },
        ],
      },
    });

String _dashboard(List<Map<String, dynamic>> jobs) => jsonEncode({
      'error_code': 0,
      'message': 'ok',
      'data': {'jobs_left': 1, 'total_jobs': 5, 'assisted_jobs': 1, 'assisted_jobs_left': 1, 'job_list': jobs},
    });

const Map<String, dynamic> _cfo = {
  'job_id': 101,
  'job_status': 'opened',
  'job_title': 'Chief Financial Officer',
  'posted_on': 'Tue, 13 Oct 2026',
  'view_count': 142,
  'applied_count': 18,
  'not_reviewed_count': 11,
  'shortlisted_count': 4,
  'assigned_user_name': 'Priya Nair',
  'employer_id': 'u-priya',
};

void main() {
  late EmployerNavStore nav;

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  Future<void> pumpHome(WidgetTester tester, {List<Map<String, dynamic>> jobs = const [_cfo], String plan = 'Premium', String payment = 'Active'}) async {
    tester.view.physicalSize = _phone * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = switch (request.url.path) {
          '/user_dashboard_details' => _user(plan: plan, payment: payment),
          '/get_new_home_dashboard' => _dashboard(jobs),
          _ => '{"error_code":0,"message":"ok","data":{}}',
        };
        return http.Response(body, 200);
      }),
    );
    final user = UserStore(UserService(api));
    await user.load();
    nav = EmployerNavStore();
    final json = EmployerHomeJson.fromMap({
      'sort_options': [
        {'value': 'default', 'label': 'Default'},
        {'value': 'asc', 'label': 'A-Z'},
      ],
      'status_options': [
        {'value': 'opened', 'label': 'Open', 'description': 'Visible to candidates and accepting applications'},
        {'value': 'closed', 'label': 'Closed', 'description': 'Hiring is complete. No new applications'},
        {'value': 'paused', 'label': 'Paused', 'description': 'Hidden for now. You can reopen it any time'},
      ],
    });
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: user),
          ChangeNotifierProvider.value(value: nav),
          ChangeNotifierProvider(create: (_) => EmployerHomeStore(EmployerHomeService(api), json: json)),
        ],
        child: const MaterialApp(home: Scaffold(body: EmployerHomeScreen())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the organisation header, allowances and a job card', (tester) async {
    await pumpHome(tester);
    expect(find.byType(EmployerTopBar), findsOneWidget, reason: 'the same top bar as the other tabs');
    expect(find.byType(AppTopBar), findsOneWidget);
    expect(find.text('PN'), findsOneWidget);
    expect(find.text('Northwind Labs'), findsOneWidget);
    expect(find.text('Job posts'), findsOneWidget);
    expect(find.text('Assisted search'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Chief Financial Officer'), findsOneWidget);
    expect(find.text('Managed by Priya Nair'), findsOneWidget);
    expect(find.text('Posted on Tue, 13 Oct 2026'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('View applicants'), findsOneWidget);
    expect(find.text('Post a job'), findsOneWidget);
  });

  testWidgets('an empty open list invites the first post', (tester) async {
    await pumpHome(tester, jobs: const []);
    expect(find.text('No job posts yet'), findsOneWidget);
    expect(find.text('Post a job'), findsOneWidget);
  });

  testWidgets('typing in the search box filters the cards', (tester) async {
    await pumpHome(tester, jobs: [
      _cfo,
      {..._cfo, 'job_id': 102, 'job_title': 'VP, Operations'},
    ]);
    expect(find.byType(HomeJobCard), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'vp');
    await tester.pump();
    expect(find.byType(HomeJobCard), findsOneWidget);
    expect(find.text('VP, Operations'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No job posts found'), findsOneWidget);
  });

  testWidgets('the sort chip opens the sort sheet', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.bySemanticsLabel('Sort by, Default'));
    await tester.pumpAndSettle();
    expect(find.text('Sort by'), findsOneWidget);
    expect(find.text('A-Z'), findsOneWidget);
    expect(find.text('Apply'), findsOneWidget);
  });

  testWidgets('the job menu lists view, edit and assign for an open job', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.byTooltip('Job actions for Chief Financial Officer'));
    await tester.pumpAndSettle();
    expect(find.text('View job details'), findsOneWidget);
    expect(find.text('Edit job post'), findsOneWidget);
    expect(find.text('Assign job'), findsOneWidget);
  });

  testWidgets('the status button opens the change-status sheet with the paused warning', (tester) async {
    await pumpHome(tester, jobs: [
      {..._cfo, 'job_status': 'paused'},
    ]);
    await tester.tap(find.bySemanticsLabel('Job status, Paused. Change'));
    await tester.pumpAndSettle();
    expect(find.text('Change job status'), findsOneWidget);
    expect(find.text('Candidates will not be able to apply while this post is paused.'), findsOneWidget);
    expect(find.text('Confirm change'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('a closed job shows no status change', (tester) async {
    await pumpHome(tester, jobs: [
      {..._cfo, 'job_status': 'closed'},
    ]);
    expect(find.bySemanticsLabel('Job status, Closed'), findsOneWidget);
    expect(find.bySemanticsLabel('Job status, Closed. Change'), findsNothing);
  });

  testWidgets('a plan that cannot post gets the upgrade prompt instead of the form', (tester) async {
    await pumpHome(tester, plan: 'Beta');
    await tester.tap(find.text('Post a job'));
    await tester.pumpAndSettle();
    expect(find.text('Please upgrade your plan to continue posting new jobs.'), findsOneWidget);
    expect(find.text('Upgrade your plan'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Upgrade your plan'), findsNothing);
  });

  testWidgets('View applicants hands the job to the Applicants tab', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('View applicants'));
    await tester.pump();
    expect(nav.tab, EmployerTab.applicants);
    expect(nav.takeApplicantsJob(), (jobId: '101', status: 'Open'));
    expect(nav.applicantsJob, isNull);
  });
}
