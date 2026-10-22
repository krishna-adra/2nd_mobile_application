import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/auth/employer_signup_account_screen.dart';
import 'package:second_careers/app/employer/auth/employer_signup_details_screen.dart';
import 'package:second_careers/app/employer/auth/employer_signup_success_screen.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/employer/pricing/employer_checkout_screen.dart';
import 'package:second_careers/app/employer/pricing/employer_pricing_screen.dart';
import 'package:second_careers/components/common/buttons/accent_button.dart';
import 'package:second_careers/json/employer/employer_auth_json.dart';
import 'package:second_careers/json/employer/employer_pricing_json.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/services/employer/employer_signup_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_checkout_store.dart';
import 'package:second_careers/store/employer/employer_pricing_store.dart';
import 'package:second_careers/store/employer/employer_signup_store.dart';

import 'support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
const Size _phone = Size(390, 1800);
const String _statusBody =
    '{"error_code":200,"message":"ok","data":{"country":"India","email_id":"priya@northwind.example","product_plan":"Premium","payment_status":"active","remaining_days":42,"is_cancelled":"N","from_stripe":"N"}}';
const String _expiredBody =
    '{"error_code":200,"message":"ok","data":{"country":"India","email_id":"priya@northwind.example","product_plan":"Premium","payment_status":"expired","remaining_days":0,"is_cancelled":"N","from_stripe":"N"}}';
const String _userBody =
    '{"error_code":200,"message":"ok","data":{"name_of_firm":"Northwind Labs","first_name":"Priya","last_name":"Nair","address":"","location":"Pune, India","zip_code":"","gst_exempt":"No","gst_details":""}}';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  late ApiClient api;
  late EmployerSignupStore signup;
  late List<String> routes;
  late String statusBody;

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  setUp(() {
    routes = [];
    statusBody = _statusBody;
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = switch (request.url.path) {
          EmployerEndpoints.checkoutStatus => statusBody,
          EmployerEndpoints.checkoutUser => _userBody,
          _ => '{"error_code":0,"message":"ok","data":{}}',
        };
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
    signup = EmployerSignupStore(EmployerSignupService(api), kEmployerSignupSteps);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = _phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final authData = EmployerAuthJson.fromJson(
      _json('assets/json/employer/auth.json'),
      jsonDecode(File('assets/json/employer/country_codes.json').readAsStringSync()) as List,
    );
    final pricingService = EmployerPricingService(api);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<EmployerAuthJson?>.value(value: authData),
          Provider<EmployerPricingJson?>.value(value: EmployerPricingJson.fromJson(_json('assets/json/employer/pricing.json'))),
          ChangeNotifierProvider.value(value: signup),
          ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
          ChangeNotifierProvider(create: (_) => EmployerPricingStore(pricingService)),
          ChangeNotifierProvider(create: (_) => EmployerCheckoutStore(pricingService)),
        ],
        child: MaterialApp(
          home: screen,
          onGenerateRoute: (settings) {
            routes.add(settings.name ?? '');
            return MaterialPageRoute<void>(builder: (_) => Scaffold(body: Text('route ${settings.name}')), settings: settings);
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  group('signup', () {
    testWidgets('step 1 shows the web errors when submitted empty', (tester) async {
      await pumpScreen(tester, const EmployerSignupAccountScreen());
      expect(find.text('Step 1 of 2'), findsOneWidget);

      await tester.tap(find.text('Create account'));
      await tester.pump();

      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Organization name is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('You must accept the Terms & Privacy Policy to create an account'), findsOneWidget);
    });

    testWidgets('step 1 skips ahead when the account step is done', (tester) async {
      signup.resumeFrom('priya@northwind.example', 'new_user_signup');
      await pumpScreen(tester, const EmployerSignupAccountScreen());
      await tester.pump();
      expect(routes, [EmployerRoutes.signupDetails]);
    });

    testWidgets('step 2 returns to step 1 when it was not done', (tester) async {
      await pumpScreen(tester, const EmployerSignupDetailsScreen());
      await tester.pump();
      expect(routes, [EmployerRoutes.signupAccount]);
    });

    testWidgets('step 2 shows the web errors when submitted empty', (tester) async {
      signup.resumeFrom('priya@northwind.example', 'new_user_signup');
      await pumpScreen(tester, const EmployerSignupDetailsScreen());
      expect(find.text('Step 2 of 2'), findsOneWidget);
      expect(find.text('+91'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(find.text('First Name is required'), findsOneWidget);
      expect(find.text('Please select an industry'), findsOneWidget);
      expect(find.text('Please select a partner type'), findsOneWidget);
      expect(find.text('Phone number is required'), findsOneWidget);
    });

    testWidgets('the success page greets the new employer and lists the tips', (tester) async {
      await signup.submitAccount(email: 'priya@northwind.example', organizationName: 'Northwind Labs', password: 'Strong@123');
      await signup.submitDetails(
        firstName: 'Priya',
        lastName: 'Nair',
        designation: 'Head of People',
        industry: 'Finance',
        organizationType: 'Startup (0 - 250 employees)',
        website: 'northwind.example',
        city: 'Pune',
        country: 'India',
        dialCode: '91',
        countryIso: 'in',
        phone: '9876543210',
      );
      await pumpScreen(tester, const EmployerSignupSuccessScreen());

      expect(find.text('You’re in, Priya!'), findsOneWidget);
      expect(find.textContaining('Northwind Labs is set up.'), findsOneWidget);
      expect(find.text('Complete Your Profile'), findsOneWidget);
      expect(find.text('Go to my dashboard'), findsOneWidget);
    });
  });

  group('pricing', () {
    testWidgets('shows the popular plan, the current plan row and the footnote', (tester) async {
      await pumpScreen(tester, const EmployerPricingScreen());
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Choose your plan'), findsOneWidget);
      expect(find.text('Your plan'), findsOneWidget);
      expect(find.textContaining('Active until'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget, reason: 'status chip in the banner');
      expect(find.text('CURRENT PLAN · ACTIVE · 42 DAYS LEFT'), findsOneWidget);
      expect(find.text('Cancel subscription'), findsOneWidget);
      expect(find.text('Current plan'), findsOneWidget, reason: 'disabled call to action');
      expect(find.textContaining('Prices exclude 18% GST.'), findsOneWidget);
    });

    testWidgets('choosing the current plan disables the call to action', (tester) async {
      await pumpScreen(tester, const EmployerPricingScreen());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Premium').first);
      await tester.pump();

      expect(find.text('Current plan'), findsWidgets);
      expect(find.text('Subscribe to Premium'), findsNothing);
    });

    testWidgets('subscribing opens checkout with the plan name', (tester) async {
      await pumpScreen(tester, const EmployerPricingScreen());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Platinum').last);
      await tester.pump();
      await tester.tap(find.text('Upgrade to Platinum'));
      await tester.pumpAndSettle();

      expect(routes, [EmployerRoutes.checkout]);
    });
  });

  group('checkout', () {
    setUp(() => statusBody = _expiredBody);

    testWidgets('shows the summary, billing form and the total', (tester) async {
      await pumpScreen(tester, const EmployerCheckoutScreen(plan: 'Premium'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(find.text('Premium plan'), findsOneWidget);
      expect(find.text('Payment summary'), findsOneWidget);
      expect(find.text('Premium, 1 year'), findsOneWidget);
      expect(find.text('₹59,000'), findsNWidgets(2));
      expect(find.text('GST details *'), findsOneWidget);
      expect(find.text('Check out'), findsNWidgets(2), reason: 'page title and button');
    });

    testWidgets('adding assisted search updates the total and checking out validates', (tester) async {
      await pumpScreen(tester, const EmployerCheckoutScreen(plan: 'Premium'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      await tester.tap(find.text('Add assisted search'));
      await tester.pump();
      expect(find.text('₹94,400'), findsNWidgets(2));

      await tester.tap(find.byType(AccentButton));
      await tester.pump();
      expect(find.text('Address is required'), findsOneWidget);
      expect(find.text('Zip code is required'), findsOneWidget);
    });

    testWidgets('an unknown plan goes back to pricing', (tester) async {
      await pumpScreen(tester, const EmployerCheckoutScreen(plan: 'Gold'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(routes, contains(EmployerRoutes.pricing));
    });
  });
}
