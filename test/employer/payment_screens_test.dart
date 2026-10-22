import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/employer/pricing/employer_pricing_routes.dart';
import 'package:second_careers/app/employer/pricing/payment_failure_screen.dart';
import 'package:second_careers/app/employer/pricing/payment_success_screen.dart';
import 'package:second_careers/models/employer/payment_args.dart';
import 'package:second_careers/models/employer/payment_return.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_payment_store.dart';
import 'package:second_careers/store/employer/employer_pricing_store.dart';

import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
const Size _phone = Size(390, 844);
const PaymentSummaryInfo _summary = PaymentSummaryInfo(plan: 'Premium', amount: '₹2,36,000', billingPeriod: '2 years', gateway: 'razorpay');
const PaymentResultArgs _successArgs = PaymentResultArgs(
  paymentReturn: PaymentReturn(outcome: PaymentOutcome.success, userId: 'priya@northwind.example', from: 'employer', sessionId: 'cs_test_a1b2c3d4e5f6', byRazorpay: true),
  summary: _summary,
  email: 'priya@northwind.example',
);
const PaymentResultArgs _failureArgs = PaymentResultArgs(
  paymentReturn: PaymentReturn(outcome: PaymentOutcome.failure, userId: 'priya@northwind.example', from: 'employer', reason: 'Payment Window Closed'),
  summary: _summary,
  email: 'priya@northwind.example',
);

String _fixture(String name) => File('assets/mock/employer/$name.json').readAsStringSync();

void main() {
  late String statusFixture;
  late List<String> routes;
  late EmployerPaymentStore payment;

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  setUp(() {
    statusFixture = 'get_checkout_status';
    routes = [];
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = _phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = switch (request.url.path) {
          EmployerEndpoints.checkoutStatus => _fixture(statusFixture),
          EmployerEndpoints.updateCheckoutStatus => _fixture('update_checkout_status'),
          _ => '{"error_code":0,"message":"ok","data":{}}',
        };
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
    final service = EmployerPricingService(api);
    payment = EmployerPaymentStore(service, wait: (_) async {});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: payment),
          ChangeNotifierProvider(create: (_) => EmployerPricingStore(service)),
          ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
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
  }

  testWidgets('success shows "Verifying payment" first, then the summary and both buttons', (tester) async {
    await pumpScreen(tester, const PaymentSuccessScreen(args: _successArgs));
    expect(find.text('Verifying payment…'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Payment successful'), findsOneWidget);
    expect(find.textContaining('your plan is now active'), findsOneWidget);
    expect(find.text('Premium'), findsOneWidget);
    expect(find.text('₹2,36,000'), findsOneWidget);
    expect(find.text('2 years'), findsOneWidget);
    expect(find.text('Razorpay'), findsOneWidget);
    expect(find.text('...b2c3d4e5f6'), findsOneWidget);
    expect(find.text('Go to dashboard'), findsOneWidget);
    expect(find.text('View plan'), findsOneWidget);
    expect(payment.state, PaymentVerifyState.paid);
  });

  testWidgets('Go to dashboard opens the employer home', (tester) async {
    await pumpScreen(tester, const PaymentSuccessScreen(args: _successArgs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to dashboard'));
    await tester.pumpAndSettle();
    expect(routes, [EmployerRoutes.home]);
  });

  testWidgets('a plan that never turns active shows the pending variant', (tester) async {
    statusFixture = 'get_checkout_status_pending';
    await pumpScreen(tester, const PaymentSuccessScreen(args: _successArgs));
    await tester.pumpAndSettle();

    expect(find.text('Payment pending'), findsOneWidget);
    expect(find.text('Check again'), findsOneWidget);
    expect(find.text('Payment successful'), findsNothing);
    expect(payment.state, PaymentVerifyState.pending);
  });

  testWidgets('failure shows the reason, the summary and the three actions', (tester) async {
    await pumpScreen(tester, const PaymentFailureScreen(args: _failureArgs));
    await tester.pumpAndSettle();

    expect(find.text('Payment failed'), findsOneWidget);
    expect(find.textContaining('Payment Window Closed'), findsOneWidget);
    expect(find.text('Payment summary'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Back to plans'), findsOneWidget);
    expect(find.text('Contact support'), findsOneWidget);
  });

  testWidgets('Back to plans opens the pricing page', (tester) async {
    await pumpScreen(tester, const PaymentFailureScreen(args: _failureArgs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to plans'));
    await tester.pumpAndSettle();
    expect(routes, [EmployerRoutes.pricing]);
  });

  test('payment routes take typed arguments and fall back to pricing without them', () {
    final withArgs = buildEmployerPricingRoute(const RouteSettings(name: EmployerRoutes.paymentSuccess, arguments: _successArgs));
    expect(withArgs, isA<PaymentSuccessScreen>());
    final failure = buildEmployerPricingRoute(const RouteSettings(name: EmployerRoutes.paymentFailure, arguments: _failureArgs));
    expect(failure, isA<PaymentFailureScreen>());
    final withoutArgs = buildEmployerPricingRoute(const RouteSettings(name: EmployerRoutes.paymentSuccess));
    expect(withoutArgs, isNot(isA<PaymentSuccessScreen>()));
  });
}
