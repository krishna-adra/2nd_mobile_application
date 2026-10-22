import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_signup_service.dart';
import 'package:second_careers/store/employer/employer_signup_store.dart';
import 'package:second_careers/utils/hash.dart';

import 'support/memory_token_storage.dart';

const String _okBody = '{"error_code":0,"message":"ok","data":{}}';
const String _failBody = '{"error_code":1,"message":"Email already registered","data":{}}';

void main() {
  late List<http.Request> sent;
  late String answer;
  late ApiClient api;
  late EmployerSignupStore store;

  setUp(() {
    sent = [];
    answer = _okBody;
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        sent.add(request);
        return http.Response(answer, 200, headers: {'content-type': 'application/json'});
      }),
    );
    store = EmployerSignupStore(EmployerSignupService(api), kEmployerSignupSteps);
  });

  Map<String, dynamic> lastBody() => jsonDecode(sent.last.body) as Map<String, dynamic>;

  Future<bool> submitDetails() => store.submitDetails(
        firstName: 'Priya',
        lastName: 'Nair',
        designation: 'Head of People',
        industry: 'Finance',
        organizationType: 'Small (251 - 1000 employees)',
        website: 'northwind.example',
        city: 'Pune',
        country: 'India',
        dialCode: '91',
        countryIso: 'in',
        phone: '098765 43210',
      );

  group('step 1', () {
    test('posts the account with a hashed password and the employer role', () async {
      expect(api.role, UserRole.professional);
      final ok = await store.submitAccount(email: 'priya@northwind.example', organizationName: 'Northwind Labs', password: 'Strong@123');

      expect(ok, isTrue);
      expect(sent.single.url.path, EmployerEndpoints.employerRegister);
      expect(sent.single.headers['x-role'], 'employer');
      expect(lastBody(), {
        'flag': 'new_user_signup',
        'email_id': 'priya@northwind.example',
        'organization_name': 'Northwind Labs',
        'terms_and_conditions': true,
        'user_pwd': sha256Hex('Strong@123'),
        'login_mode': 'Manual',
      });
      expect(api.role, UserRole.professional, reason: 'the client goes back to the role it had');
      expect(store.hasAccountStep, isTrue);
      expect(store.email, 'priya@northwind.example');
      expect(store.organizationName, 'Northwind Labs');
    });

    test('keeps the step open and reports the server message on failure', () async {
      answer = _failBody;
      final ok = await store.submitAccount(email: 'a@b.co', organizationName: 'X', password: 'Strong@123');

      expect(ok, isFalse);
      expect(store.error, 'Email already registered');
      expect(store.hasAccountStep, isFalse);
      expect(store.isBusy, isFalse);
    });
  });

  group('step 2', () {
    test('posts the details the way the web does', () async {
      await store.submitAccount(email: 'priya@northwind.example', organizationName: 'Northwind Labs', password: 'Strong@123');
      final ok = await submitDetails();

      expect(ok, isTrue);
      expect(lastBody(), {
        'flag': 'employer_account_details',
        'email_id': 'priya@northwind.example',
        'first_name': 'Priya',
        'last_name': 'Nair',
        'designation': 'Head of People',
        'industry': 'Finance',
        'organization_type': 'Small (251 - 1000 employees)',
        'website': 'northwind.example',
        'location': 'Pune, India',
        'city': 'Pune',
        'country': 'India',
        'city_from_dropdown': true,
        'country_code': '91',
        'country_iso': 'in',
        'contact_number': '9876543210',
      });
      expect(store.hasDetailsStep, isTrue);
      expect(store.firstName, 'Priya');
    });
  });

  group('resume', () {
    test('a login after step 1 marks only step 1 done', () {
      store.resumeFrom('priya@northwind.example', 'new_user_signup');
      expect(store.hasAccountStep, isTrue);
      expect(store.hasDetailsStep, isFalse);
      expect(store.email, 'priya@northwind.example');
    });

    test('an unknown status marks nothing done', () {
      store.resumeFrom('priya@northwind.example', 'about_you');
      expect(store.completed, isEmpty);
    });

    test('step 2 can follow a resumed login', () async {
      store.resumeFrom('priya@northwind.example', 'new_user_signup');
      await submitDetails();
      expect(lastBody()['email_id'], 'priya@northwind.example');
      expect(store.hasDetailsStep, isTrue);
    });
  });
}
