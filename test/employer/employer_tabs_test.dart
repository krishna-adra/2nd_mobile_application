import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/pool/employer_pool_screen.dart';
import 'package:second_careers/app/employer/profile/employer_profile_screen.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';

import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];

Map<String, Object?> _responses({int total = 25, bool owner = true}) => {
      EmployerEndpoints.userDashboardDetails: {
        'notification_count': 0,
        'user_details': [
          {'first_name': 'Priya', 'last_name': 'Nair', 'email_id': 'priya@northwind.example', 'pricing_category': 'Premium', 'payment_status': 'Active', 'user_role': owner ? 'employer' : 'recruiter'},
        ],
      },
      EmployerEndpoints.poolDashboard: {
        'total_professionals': total,
        'final_result': [
          {
            'professional_id': '2C-PR-104518',
            'about': 'Chief people officer with 22 years across fintech.',
            'location': 'Pune, India',
            'location_preference': 'Hybrid',
            'willing_to_relocate': 'Yes',
            'yrs_of_experience': 22,
            'experience': [
              {'job_title': 'Chief Human Resources Officer', 'company_name': 'Lumen Payments Pvt. Ltd.'},
            ],
            'skills': [
              for (final name in ['Talent strategy', 'Fintech', 'Org design', 'Compensation', 'M&A']) {'skill_name': name},
            ],
          },
        ],
      },
      EmployerEndpoints.profileDashboard: {
        'company_name': 'Northwind Labs',
        'pricing_category': 'Premium',
        'website_url': 'northwindlabs.example',
        'org_type': 'Small (251 - 1000 employees)',
        'city': 'Pune',
        'country': 'India',
        'sector': 'Finance',
        'company_description': 'We build treasury software.',
        'hiring_team': [
          {'user_id': 1, 'first_name': 'Priya', 'last_name': 'Nair', 'title': 'Head of People', 'country_code': '91', 'phone_number': '98450 11204', 'email_id': 'priya@northwind.example', 'role_name': 'OWNER', 'assigned_jobs_count': 2},
          {'user_id': 2, 'first_name': 'Arjun', 'last_name': 'Mehta', 'title': 'Talent Partner', 'country_code': '91', 'phone_number': '98860 20318', 'email_id': 'arjun@northwind.example', 'role_name': 'recruiter', 'assigned_jobs_count': 1},
        ],
      },
    };

void main() {
  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  Future<void> pump(WidgetTester tester, Widget screen, {required EmployerTab tab, Map<String, Object?>? responses, bool settle = true}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = responses ?? _responses();
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async => http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': data[request.url.path] ?? {}}), 200)),
    );
    final nav = EmployerNavStore()..select(tab);
    final user = UserStore(UserService(api));
    await user.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: user),
          ChangeNotifierProvider.value(value: nav),
          ChangeNotifierProvider(create: (_) => EmployerPoolStore(EmployerPoolService(api))),
          ChangeNotifierProvider(create: (_) => EmployerProfileStore(EmployerProfileService(api))),
        ],
        child: MaterialApp(home: Scaffold(body: screen)),
      ),
    );
    // The skeleton pulses for as long as it shows, so it never settles.
    await (settle ? tester.pumpAndSettle() : tester.pump(const Duration(milliseconds: 50)));
  }

  group('Pool tab', () {
    testWidgets('shows the first page with the result line and a card', (tester) async {
      await pump(tester, const EmployerPoolScreen(), tab: EmployerTab.pool);
      expect(find.text('Talent pool'), findsOneWidget);
      expect(find.text('Showing 1 of 25 profiles'), findsOneWidget);
      expect(find.text('Chief Human Resources Officer'), findsOneWidget);
      expect(find.text('Lumen Payments Pvt. Ltd.'), findsOneWidget);
      expect(find.text('22 years experience'), findsOneWidget);
      expect(find.text('Willing to relocate'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('ID 2C-PR-104518'), findsOneWidget);
      expect(find.text('Anonymous profile'), findsOneWidget);
      expect(find.text('Invite to apply'), findsOneWidget);
    });

    testWidgets('does not load until the tab is shown', (tester) async {
      await pump(tester, const EmployerPoolScreen(), tab: EmployerTab.home, settle: false);
      expect(find.text('Chief Human Resources Officer'), findsNothing);
    });

    testWidgets('an empty search submit warns instead of searching', (tester) async {
      await pump(tester, const EmployerPoolScreen(), tab: EmployerTab.pool);
      await tester.tap(find.byType(TextField));
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(find.text('Please enter a search term.'), findsOneWidget);
    });

    testWidgets('shows the empty state with a way back when nothing matches', (tester) async {
      final responses = _responses()..[EmployerEndpoints.poolDashboard] = {'total_professionals': 0, 'final_result': <Object>[]};
      await pump(tester, const EmployerPoolScreen(), tab: EmployerTab.pool, responses: responses);
      expect(find.text('No profiles yet'), findsOneWidget);
      expect(find.text('Showing 0 of 0 profiles'), findsOneWidget);
    });
  });

  group('Me tab', () {
    testWidgets('shows the organisation, its details and the team', (tester) async {
      await pump(tester, const EmployerProfileScreen(), tab: EmployerTab.profile);
      expect(find.text('Organisation'), findsOneWidget);
      expect(find.text('Northwind Labs'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('northwindlabs.example'), findsOneWidget);
      expect(find.text('Small (251 - 1000 employees)'), findsOneWidget);
      expect(find.text('Pune, India'), findsOneWidget);
      await tester.dragUntilVisible(find.text('Add users'), find.byType(ListView).first, const Offset(0, -300));
      expect(find.text('Managed posts: 2'), findsOneWidget);
      expect(find.text('+91 98450 11204'), findsOneWidget);
      expect(find.text('Owner access'), findsOneWidget);
      expect(find.text('Recruiter access'), findsOneWidget);
      expect(find.textContaining('Upgrade plan', findRichText: true), findsOneWidget);
    });

    testWidgets('the owner can edit both people and delete only the recruiter', (tester) async {
      await pump(tester, const EmployerProfileScreen(), tab: EmployerTab.profile);
      await tester.dragUntilVisible(find.text('Add users'), find.byType(ListView).first, const Offset(0, -300));
      expect(find.byTooltip('Edit Priya Nair'), findsOneWidget);
      expect(find.byTooltip('Edit Arjun Mehta'), findsOneWidget);
      expect(find.byTooltip('Delete Priya Nair'), findsNothing);
      expect(find.byTooltip('Delete Arjun Mehta'), findsOneWidget);
    });

    testWidgets('a recruiter cannot edit the organisation or add users', (tester) async {
      await pump(tester, const EmployerProfileScreen(), tab: EmployerTab.profile, responses: _responses(owner: false));
      expect(find.bySemanticsLabel('Update organisation logo'), findsNothing);
      expect(find.bySemanticsLabel('Edit organisation details'), findsNothing);
      await tester.dragUntilVisible(find.text('Add users'), find.byType(ListView).first, const Offset(0, -300));
      expect(find.byTooltip('Edit Priya Nair'), findsNothing);
      expect(find.byTooltip('Delete Arjun Mehta'), findsNothing);
      final button = tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Add users'));
      expect(button.onPressed, isNull);
    });
  });
}
