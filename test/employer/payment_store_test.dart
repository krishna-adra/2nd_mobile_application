import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/models/employer/payment_return.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/store/employer/employer_payment_store.dart';

import '../support/memory_token_storage.dart';

const PaymentReturn _stripeReturn = PaymentReturn(outcome: PaymentOutcome.success, userId: 'priya@northwind.example', from: 'employer', sessionId: 'cs_test_1');
const PaymentReturn _razorpayReturn = PaymentReturn(outcome: PaymentOutcome.success, userId: 'priya@northwind.example', from: 'employer', byRazorpay: true);

String _fixture(String name) => File('assets/mock/employer/$name.json').readAsStringSync();

void main() {
  late List<http.Request> sent;
  late List<Duration> waits;
  late int statusCalls;
  late String Function(int call) statusFor;
  late EmployerPaymentStore store;

  setUp(() {
    sent = [];
    waits = [];
    statusCalls = 0;
    statusFor = (_) => _fixture('get_checkout_status');
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        sent.add(request);
        final body = switch (request.url.path) {
          EmployerEndpoints.checkoutStatus => statusFor(++statusCalls),
          EmployerEndpoints.updateCheckoutStatus => '{"error_code":0,"message":"ok","data":{"message":"Card declined by the bank"}}',
          _ => '{"error_code":0,"message":"ok","data":{}}',
        };
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
    store = EmployerPaymentStore(EmployerPricingService(api), wait: (d) async => waits.add(d));
  });

  Map<String, dynamic> updateBody() => jsonDecode(sent.firstWhere((r) => r.url.path == EmployerEndpoints.updateCheckoutStatus).body) as Map<String, dynamic>;

  test('success reports like the web, then confirms a live plan on the first check', () async {
    await store.verifySuccess(_stripeReturn, userId: 'priya@northwind.example', expectedPlan: 'Premium');
    expect(updateBody(), {'user_id': 'priya@northwind.example', 'session_id': 'cs_test_1', 'flag': 'success'});
    expect(store.state, PaymentVerifyState.paid);
    expect(store.status?.plan, 'Premium');
    expect(store.checks, 1);
    expect(waits, isEmpty);
  });

  test('polls with a growing delay until the plan turns active', () async {
    statusFor = (call) => _fixture(call < 3 ? 'get_checkout_status_pending' : 'get_checkout_status');
    await store.verifySuccess(_stripeReturn, userId: 'priya@northwind.example', expectedPlan: 'Premium');
    expect(store.state, PaymentVerifyState.paid);
    expect(store.checks, 3);
    expect(waits, kStripePollDelays.take(2));
  });

  test('gives up as pending after the Stripe delays', () async {
    statusFor = (_) => _fixture('get_checkout_status_pending');
    await store.verifySuccess(_stripeReturn, userId: 'priya@northwind.example', expectedPlan: 'Premium');
    expect(store.state, PaymentVerifyState.pending);
    expect(store.checks, kStripePollDelays.length + 1);
    expect(waits, kStripePollDelays);
  });

  test('a Razorpay return waits longer', () async {
    statusFor = (_) => _fixture('get_checkout_status_pending');
    await store.verifySuccess(_razorpayReturn, userId: 'priya@northwind.example', expectedPlan: 'Premium');
    expect(store.state, PaymentVerifyState.pending);
    expect(waits, kRazorpayPollDelays);
    final total = kRazorpayPollDelays.fold(Duration.zero, (sum, d) => sum + d);
    expect(total.inSeconds, greaterThanOrEqualTo(70));
  });

  test('a live plan of another tier is not this payment', () async {
    await store.verifySuccess(_stripeReturn, userId: 'a@b.example', expectedPlan: 'Platinum');
    expect(store.state, PaymentVerifyState.pending);
  });

  test('Express is checked as the backend plan Basic; assisted search accepts any live plan', () async {
    expect(EmployerPaymentStore.isPaid(const EmployerPlanStatus(plan: 'Basic', paymentStatus: 'active', remainingDays: 30), expectedPlan: 'Express'), isTrue);
    await store.verifySuccess(
      const PaymentReturn(outcome: PaymentOutcome.success, userId: 'a@b.example', isAssistedSearch: true),
      userId: 'a@b.example',
      expectedPlan: 'Platinum',
    );
    expect(store.state, PaymentVerifyState.paid);
  });

  test('failure reports flag failure and keeps the backend message', () async {
    await store.reportFailure(
      const PaymentReturn(outcome: PaymentOutcome.failure, userId: 'a@b.example', reason: 'Payment Window Closed'),
      userId: 'a@b.example',
    );
    expect(updateBody()['flag'], 'failure');
    expect(store.state, PaymentVerifyState.failed);
    expect(store.message, 'Card declined by the bank');
  });

  test('mock fixtures parse as paid, pending and failed states', () {
    EmployerPlanStatus read(String name) => EmployerPlanStatus.fromJson(((jsonDecode(_fixture(name)) as Map<String, dynamic>)['data']) as Map<String, dynamic>);
    expect(EmployerPaymentStore.isPaid(read('get_checkout_status')), isTrue);
    expect(EmployerPaymentStore.isPaid(read('get_checkout_status_pending')), isFalse);
    expect(EmployerPaymentStore.isPaid(read('get_checkout_status_failed')), isFalse);
    expect(read('get_checkout_status_failed').isExpired, isTrue);
  });
}
