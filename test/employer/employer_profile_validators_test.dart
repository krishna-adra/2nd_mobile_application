import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/team_member_form.dart';
import 'package:second_careers/validate/employer/employer_profile_validators.dart';

void main() {
  group('validateOrganisationDetails', () {
    test('lists every missing field with the web message', () {
      final errors = validateOrganisationDetails();
      expect(errors, {
        'org_type': 'Organization type is required',
        'sector': 'Sector is required',
        'city': 'City is required',
        'country': 'Country is required',
        'website_url': 'Website URL is required',
      });
    });

    test('accepts complete details', () {
      expect(validateOrganisationDetails(orgType: 'Non-Profit', sector: 'Finance', city: 'Pune', country: 'India', websiteUrl: 'a.example'), isEmpty);
    });
  });

  group('validateOrganisationDescription', () {
    test('rejects blank text', () {
      expect(validateOrganisationDescription('   ')['org_desc'], 'Organization description is required');
    });

    test('accepts text', () {
      expect(validateOrganisationDescription('We build things'), isEmpty);
    });
  });

  group('validateTeamMember', () {
    Map<String, String> check({String email = 'arjun@northwind.example', String phone = '9886020318'}) => validateTeamMember(
          accessType: 'recruiter',
          countryCode: '91',
          email: email,
          firstName: 'Arjun',
          lastName: 'Mehta',
          contactNumber: phone,
          designation: 'Talent Partner',
        );

    test('requires every field', () {
      final errors = validateTeamMember();
      expect(errors['access_type'], 'Access type is required');
      expect(errors['country_code'], 'Country code is required');
      expect(errors['email_id'], 'Email ID is required');
      expect(errors['first_name'], 'First name is required');
      expect(errors['last_name'], 'Last name is required');
      expect(errors['phone_number'], 'Phone Number is required');
      expect(errors['designation'], 'Designation is required');
    });

    test('blocks free mail providers like the web', () {
      for (final domain in ['gmail.com', 'yahoo.com', 'hotmail.com', 'rediffmail.com']) {
        expect(check(email: 'arjun@$domain')['email_id'], 'Please enter a valid email ID', reason: domain);
      }
    });

    test('rejects a malformed email', () {
      expect(check(email: 'arjun')['email_id'], 'Please enter a valid email ID');
    });

    test('accepts a work email', () {
      expect(check(), isEmpty);
    });
  });

  test('validateDeleteTeamMember needs an id', () {
    expect(validateDeleteTeamMember('')['user_id'], 'User ID is required');
    expect(validateDeleteTeamMember('502'), isEmpty);
  });

  group('TeamMemberForm', () {
    test('builds the add body without ids', () {
      const form = TeamMemberForm(firstName: ' Arjun ', lastName: 'Mehta', designation: 'Talent Partner', countryCode: '91', phone: '09886020318', email: ' arjun@northwind.example ', access: 'recruiter');
      expect(form.validate(), isEmpty);
      expect(form.toPayload(), {
        'access_type': 'recruiter',
        'country_code': '91',
        'email_id': 'arjun@northwind.example',
        'first_name': 'Arjun',
        'last_name': 'Mehta',
        'contact_number': '9886020318',
        'designation': 'Talent Partner',
      });
    });

    test('an edit carries the user id twice, as the web does', () {
      const form = TeamMemberForm(userId: '502', firstName: 'A', lastName: 'M', designation: 'D', countryCode: '91', phone: '1', email: 'a@b.example', access: 'recruiter');
      final payload = form.toPayload();
      expect(payload['user_id'], 502);
      expect(payload['sub_user_id'], 502);
      expect(form.isEdit, isTrue);
    });

    test('flags an empty form', () {
      expect(const TeamMemberForm().validate().length, 7);
    });
  });
}
