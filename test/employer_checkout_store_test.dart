import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/json/employer/employer_pricing_json.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/store/employer/employer_checkout_store.dart';
import 'package:second_careers/store/employer/employer_pricing_store.dart';

import 'support/memory_token_storage.dart';

const String _statusBody =
    '{"error_code":200,"message":"ok","data":{"country":"India","email_id":"priya@northwind.example","product_plan":"Premium","payment_status":"active","remaining_days":42,"is_cancelled":"N","from_stripe":"N"}}';
const String _userBody =
    '{"error_code":200,"message":"ok","data":{"name_of_firm":"Northwind Labs","first_name":"Priya","last_name":"Nair","address":"","location":"Pune, India","zip_code":"","gst_exempt":"","gst_details":""}}';
const String _sessionBody = '{"error_code":200,"message":"ok","data":{"url":"checkout.example.org/s/1","id":"sub_1"}}';
const String _failBody = '{"error_code":1,"message":"Plan not found","data":{}}';

void main() {
  late List<http.Request> sent;
  late String sessionAnswer;
  late EmployerPricingService service;
  late EmployerPricingJson pricing;

  setUp(() {
    sent = [];
    sessionAnswer = _sessionBody;
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        sent.add(request);
        final body = switch (request.url.path) {
          EmployerEndpoints.checkoutStatus => _statusBody,
          EmployerEndpoints.checkoutUser => _userBody,
          EmployerEndpoints.createCheckoutSession => sessionAnswer,
          _ => '{"error_code":200,"message":"ok","data":{}}',
        };
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
    service = EmployerPricingService(api);
    pricing = EmployerPricingJson.fromJson(jsonDecode(File('assets/json/employer/pricing.json').readAsStringSync()) as Map<String, dynamic>);
  });

  Future<EmployerCheckoutStore> started({String plan = 'Premium', String country = 'India', bool stripe = false}) async {
    final status = EmployerPlanStatus(country: country, email: 'priya@northwind.example', plan: 'Premium', paidWithStripe: stripe);
    final store = EmployerCheckoutStore(service);
    await store.start(plan: plan, status: status, rules: pricing.rulesFor(plan, status.currency));
    return store;
  }

  Map<String, dynamic> lastBody() => jsonDecode(sent.last.body) as Map<String, dynamic>;

  group('EmployerPricingStore', () {
    test('loads the plan status', () async {
      final store = EmployerPricingStore(service);
      await store.load();
      expect(store.status?.displayPlan, 'Premium');
      expect(store.status?.remainingDays, 42);
      expect(store.isLoading, isFalse);
    });

    test('cancelling marks the plan cancelled and reads the status again', () async {
      final store = EmployerPricingStore(service);
      await store.load();
      expect(await store.cancel(fallbackEmail: 'unused@example.test'), isTrue);
      expect(store.status?.isCancelled, isTrue);
      final cancel = sent.firstWhere((r) => r.url.path == EmployerEndpoints.cancelSubscription);
      expect(jsonDecode(cancel.body), {'email_id': 'priya@northwind.example'});
      expect(sent.last.url.path, EmployerEndpoints.checkoutStatus);
    });
  });

  group('EmployerCheckoutStore', () {
    test('loads the saved billing details and starts at one year', () async {
      final store = await started();
      expect(store.details.firmName, 'Northwind Labs');
      expect(store.details.location, 'Pune, India');
      expect(store.years, 1);
      expect(store.quote?.total, closeTo(59000, 0.001));
    });

    test('keeps years and assisted jobs inside the plan limits', () async {
      final store = await started();
      store
        ..changeYears(5)
        ..changeAssistedJobs(99);
      expect(store.years, 2);
      expect(store.assistedJobs, 6);
      expect(store.isAssistedAdded, isTrue);
      store
        ..changeYears(-5)
        ..changeAssistedJobs(-99);
      expect(store.years, 1);
      expect(store.assistedJobs, 0);
      expect(store.isAssistedAdded, isFalse);
    });

    test('Express offers no extra years and at most one assisted job', () async {
      final store = await started(plan: 'Express');
      store
        ..changeYears(1)
        ..changeAssistedJobs(4);
      expect(store.quote?.years, 1);
      expect(store.assistedJobs, 1);
    });

    test('blocks the payment and lists the missing fields', () async {
      final store = await started();
      final handoff = await store.submit(email: 'priya@northwind.example', userRole: 'employer');

      expect(handoff, isNull);
      expect(store.errors['address'], 'Address is required');
      expect(store.errors['zip_code'], 'Zip code is required');
      expect(store.errors['gst_exempt'], 'GST exempt status is required');
      expect(sent.where((r) => r.url.path == EmployerEndpoints.createCheckoutSession), isEmpty);
    });

    test('editing a field clears its error', () async {
      final store = await started();
      await store.submit(email: 'a@b.co', userRole: 'employer');
      store.setAddress('12 Lake Road');
      expect(store.errors.containsKey('address'), isFalse);
      expect(store.errors.containsKey('zip_code'), isTrue);
    });

    test('creates the session with the web payload (Razorpay subscription id for paid plans)', () async {
      final store = await started();
      store
        ..setAddress('12 Lake Road')
        ..setZipCode('411001')
        ..setGstExempt('No')
        ..setGstDetails('22AAAAA0000A1Z5')
        ..setAssistedAdded(isAdded: true);
      final handoff = await store.submit(email: 'priya@northwind.example', userRole: 'employer');

      expect(lastBody(), {
        'name_of_firm': 'Northwind Labs',
        'first_name': 'Priya',
        'last_name': 'Nair',
        'address': '12 Lake Road',
        'location': 'Pune, India',
        'zip_code': '411001',
        'gst_exempt': 'no',
        'gst_details': '22AAAAA0000A1Z5',
        'assisted_job_count': 1,
        'years': 1,
        'currency': 'inr',
        'plan': 'Premium',
        'gateway': 'razorpay',
        'email_id': 'priya@northwind.example',
        'user_role': 'employer',
      });
      expect(handoff?.needsRazorpay, isTrue);
      expect(handoff?.razorpaySubscriptionId, 'sub_1');
      expect(handoff?.hasUrl, isFalse);
    });

    test('Express goes out as Basic and finishes on the hosted page', () async {
      final store = await started(plan: 'Express');
      store
        ..setAddress('12 Lake Road')
        ..setZipCode('411001')
        ..setGstExempt('Yes');
      final handoff = await store.submit(email: 'priya@northwind.example', userRole: 'employer');

      expect(lastBody()['plan'], 'Basic');
      expect(handoff?.url, 'checkout.example.org/s/1');
    });

    test('dollar payments send no GST fields and use Stripe', () async {
      final store = await started(country: 'Canada');
      store
        ..setAddress('12 Lake Road')
        ..setZipCode('M5V 2T6');
      final handoff = await store.submit(email: 'priya@northwind.example', userRole: 'employer');

      expect(lastBody()['currency'], 'usd');
      expect(lastBody()['gateway'], 'stripe');
      expect(lastBody()['gst_exempt'], '');
      expect(lastBody()['gst_details'], '');
      expect(handoff?.hasUrl, isTrue);
    });

    test('reports the server message when the session cannot be created', () async {
      final store = await started(country: 'Canada');
      store
        ..setAddress('12 Lake Road')
        ..setZipCode('M5V 2T6');
      sessionAnswer = _failBody;
      final handoff = await store.submit(email: 'priya@northwind.example', userRole: 'employer');

      expect(handoff, isNull);
      expect(store.error, 'Plan not found');
      expect(store.isSubmitting, isFalse);
    });
  });
}
