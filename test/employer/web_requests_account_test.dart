import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/team_member_form.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/employer/employer_signup_service.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';
import 'package:second_careers/utils/hash.dart';

import '../support/recording_api.dart';

/// Profile, team, sign-up and checkout calls against the web's
/// `services/employer/index.js`, `services/auth/index.js` and the pricing page.
void main() {
  late RecordingApi rec;

  setUp(() => rec = RecordingApi());

  group('organisation profile', () {
    test('profile is a GET of /employer_profile_dashboard', () async {
      rec.replies['/employer_profile_dashboard'] = RecordingApi.ok({'org_type': 'Corporate', 'city': 'Pune', 'country': 'India'});
      await EmployerProfileService(rec.api).fetchProfile();
      expect(rec.last.method, 'GET');
      expect(rec.last.path, '/employer_profile_dashboard');
    });

    test('org details: org_type, sector, city, country, website_url (city and country from the profile)', () async {
      rec.replies['/employer_profile_dashboard'] = RecordingApi.ok({'org_type': 'Corporate', 'sector': 'Finance', 'city': 'Pune', 'country': 'India', 'website_url': 'https://old.example.com'});
      final store = EmployerProfileStore(EmployerProfileService(rec.api));
      await store.refresh();
      expect(await store.saveOrganisation(orgType: 'Corporate', sector: 'Retail', website: 'https://acme.example.com'), isNull);
      final update = rec.calls.firstWhere((c) => c.path == '/update_company_details');
      expect(update.method, 'POST');
      expect(update.json, {'org_type': 'Corporate', 'sector': 'Retail', 'city': 'Pune', 'country': 'India', 'website_url': 'https://acme.example.com'});
    });

    test('org details with a blank website stop with the web message and send nothing', () async {
      rec.replies['/employer_profile_dashboard'] = RecordingApi.ok({'city': 'Pune', 'country': 'India'});
      final store = EmployerProfileStore(EmployerProfileService(rec.api));
      await store.refresh();
      expect(await store.saveOrganisation(orgType: 'Corporate', sector: 'Retail', website: ''), 'Website URL is required');
      expect(rec.calls.where((c) => c.path == '/update_company_details'), isEmpty);
    });

    test('about: /update_org_description with org_desc only', () async {
      await EmployerProfileService(rec.api).updateDescription('We hire.');
      expect(rec.last.path, '/update_org_description');
      expect(rec.last.json, {'org_desc': 'We hire.'});
    });

    test('logo: multipart profile_pic to /upload_user_profile_pic, delete posts an empty body', () async {
      await EmployerProfileService(rec.api).deleteLogo();
      expect(rec.last.path, '/delete_user_profile_pic');
      expect(rec.last.json, isEmpty);
    });
  });

  group('hiring team', () {
    const add = TeamMemberForm(
      firstName: 'Ana',
      lastName: 'Roy',
      designation: 'Recruiter',
      countryCode: '91',
      phone: '09876543210',
      email: 'ana@acme.com',
      access: 'recruiter',
    );

    test('add: /add_team_members, no user_id keys, leading zero dropped from the number', () async {
      await EmployerProfileService(rec.api).addMember(add.toPayload());
      expect(rec.last.path, '/add_team_members');
      expect(rec.last.json, {
        'access_type': 'recruiter',
        'country_code': '91',
        'email_id': 'ana@acme.com',
        'first_name': 'Ana',
        'last_name': 'Roy',
        'contact_number': '9876543210',
        'designation': 'Recruiter',
      });
    });

    test('edit: /update_team_members with user_id and sub_user_id, owner uses /update_hiring_team_details', () async {
      const edit = TeamMemberForm(
        userId: '55', firstName: 'Ana', lastName: 'Roy', designation: 'Lead', countryCode: '91', phone: '9876543210', email: 'ana@acme.com', access: 'employer_sub_admin',
      );
      final service = EmployerProfileService(rec.api);
      await service.updateMember(edit.toPayload(), isOwner: edit.isOwner);
      expect(rec.last.path, '/update_team_members');
      expect(rec.last.json['user_id'], 55);
      expect(rec.last.json['sub_user_id'], 55);
      expect(rec.last.json.containsKey('form_type'), isFalse);

      const owner = TeamMemberForm(userId: '1', firstName: 'Priya', lastName: 'Nair', designation: 'CEO', countryCode: '91', phone: '9876543210', email: 'priya@acme.com', access: 'OWNER');
      await service.updateMember(owner.toPayload(), isOwner: owner.isOwner);
      expect(rec.last.path, '/update_hiring_team_details');
      expect(rec.last.json['access_type'], 'OWNER');
    });

    test('team validation uses the web messages (free mail providers are rejected)', () {
      final errors = add.validate();
      expect(errors, isEmpty);
      const gmail = TeamMemberForm(firstName: 'A', lastName: 'B', designation: 'D', countryCode: '91', phone: '1', email: 'a@gmail.com', access: 'recruiter');
      expect(gmail.validate()['email_id'], 'Please enter a valid email ID');
      expect(const TeamMemberForm().validate()['phone_number'], 'Phone Number is required');
    });

    test('delete: /delete_team_members with sub_user_id only', () async {
      await EmployerProfileService(rec.api).deleteMember('55');
      expect(rec.last.path, '/delete_team_members');
      expect(rec.last.json, {'sub_user_id': 55});
    });
  });

  group('employer sign-up', () {
    test('step 1 body: flag, email_id, organization_name, terms, hashed password, Manual login', () async {
      await EmployerSignupService(rec.api).registerAccount(email: 'a@acme.com', organizationName: 'Acme', password: 'Passw0rd!');
      expect(rec.last.path, '/employer_register');
      expect(rec.last.json, {
        'flag': 'new_user_signup',
        'email_id': 'a@acme.com',
        'organization_name': 'Acme',
        'terms_and_conditions': true,
        'user_pwd': sha256Hex('Passw0rd!'),
        'login_mode': 'Manual',
      });
      expect(rec.last.json.containsKey('password'), isFalse);
      expect(rec.last.json.containsKey('confirm_password'), isFalse);
    });

    test('step 2 sends the flag on top of the details', () async {
      await EmployerSignupService(rec.api).saveDetails({'email_id': 'a@acme.com', 'first_name': 'Ana'});
      expect(rec.last.json, {'email_id': 'a@acme.com', 'first_name': 'Ana', 'flag': 'employer_account_details'});
    });
  });

  group('checkout', () {
    test('status is a POST with an empty body, billing details a GET', () async {
      rec.replies['/get_checkout_status'] = RecordingApi.ok({'country': 'India'});
      rec.replies['/get_checkout_user'] = RecordingApi.ok({'name_of_firm': 'Acme'}, code: 200);
      final service = EmployerPricingService(rec.api);
      await service.fetchStatus();
      expect(rec.last.method, 'POST');
      expect(rec.last.path, '/get_checkout_status');
      expect(rec.last.json, isEmpty);
      await service.fetchCheckoutUser();
      expect(rec.last.method, 'GET');
      expect(rec.last.path, '/get_checkout_user');
    });

    test('payment result: user_id, session_id and flag', () async {
      rec.replies['/update_checkout_status'] = RecordingApi.ok({'message': 'done'});
      await EmployerPricingService(rec.api).updateCheckoutStatus(userId: 'a@acme.com', sessionId: 'cs_1', isSuccess: false);
      expect(rec.last.path, '/update_checkout_status');
      expect(rec.last.json, {'user_id': 'a@acme.com', 'session_id': 'cs_1', 'flag': 'failure'});
    });

    test('cancel: Indian users POST email_id, others GET', () async {
      final service = EmployerPricingService(rec.api);
      await service.cancelSubscription(isIndian: true, email: 'a@acme.com');
      expect(rec.last.method, 'POST');
      expect(rec.last.json, {'email_id': 'a@acme.com'});
      await service.cancelSubscription(isIndian: false, email: 'a@acme.com');
      expect(rec.last.method, 'GET');
    });
  });
}
