import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/validate/common/validators.dart';
import 'package:second_careers/validate/employer/employer_payment_validator.dart';
import 'package:second_careers/validate/employer/employer_signup_validator.dart';

FormErrors _account({
  String email = 'priya@northwind.example',
  String organization = 'Northwind Labs',
  String password = 'Strong@123',
  String confirm = 'Strong@123',
  bool terms = true,
}) =>
    validateEmployerAccount(
      email: email,
      organizationName: organization,
      password: password,
      confirm: confirm,
      acceptedTerms: terms,
    );

FormErrors _details({
  String first = 'Priya',
  String last = 'Nair',
  String designation = 'Head of People',
  String? industry = 'Finance',
  String? type = 'Startup (0 - 250 employees)',
  String website = 'northwind.example',
  String? location = 'Pune',
  String phone = '9876543210',
}) =>
    validateEmployerDetails(
      firstName: first,
      lastName: last,
      designation: designation,
      industry: industry,
      organizationType: type,
      website: website,
      location: location,
      phone: phone,
    );

FormErrors _payment({
  String firm = 'Northwind Labs',
  String first = 'Priya',
  String last = 'Nair',
  String address = '12 Lake Road',
  String location = 'Pune, India',
  String zip = '411001',
  bool rupees = true,
  String exempt = 'No',
  String gst = '22AAAAA0000A1Z5',
  bool assisted = false,
  int jobs = 0,
}) =>
    validateEmployerPayment(
      firmName: firm,
      firstName: first,
      lastName: last,
      address: address,
      location: location,
      zipCode: zip,
      isRupees: rupees,
      gstExempt: exempt,
      gstDetails: gst,
      isAssistedSearchAdded: assisted,
      assistedJobCount: jobs,
    );

void main() {
  group('validateEmployerAccount', () {
    test('accepts valid input', () => expect(_account(), isEmpty));

    test('requires every field with the web messages', () {
      final errors = _account(email: '', organization: ' ', password: '', confirm: '', terms: false);
      expect(errors['email_id'], 'Email address is required');
      expect(errors['organization_name'], 'Organization name is required');
      expect(errors['password'], 'Password is required');
      expect(errors['confirm_password'], 'Please confirm your password');
      expect(errors['terms_and_conditions'], 'You must accept the Terms & Privacy Policy to create an account');
    });

    test('rejects a malformed email and a weak password', () {
      final errors = _account(email: 'nope', password: 'weak', confirm: 'weak');
      expect(errors['email_id'], 'Invalid email format');
      expect(errors['password'], kPasswordRuleMessage);
    });

    test('rejects a mismatching confirmation', () {
      expect(_account(confirm: 'Other@1234')['confirm_password'], 'Password and Confirm Password do not match');
    });
  });

  group('validateEmployerDetails', () {
    test('accepts valid input', () => expect(_details(), isEmpty));

    test('requires every field with the web messages', () {
      final errors = _details(first: '', last: '', designation: '', industry: null, type: null, website: '', location: '', phone: '');
      expect(errors['first_name'], 'First Name is required');
      expect(errors['last_name'], 'Last Name is required');
      expect(errors['designation'], 'Designation is required');
      expect(errors['industry'], 'Please select an industry');
      expect(errors['organization_type'], 'Please select a partner type');
      expect(errors['website'], 'Website is required');
      expect(errors['location'], 'Please choose a city from the dropdown list');
      expect(errors['contact_number'], 'Phone number is required');
    });
  });

  group('validateEmployerPayment', () {
    test('accepts valid rupee and dollar details', () {
      expect(_payment(), isEmpty);
      expect(_payment(rupees: false, exempt: '', gst: ''), isEmpty);
    });

    test('requires the billing fields', () {
      final errors = _payment(firm: '', first: '', last: '', address: '', location: '', zip: '');
      expect(errors['name_of_firm'], 'Name of firm is required');
      expect(errors['first_name'], 'First name is required');
      expect(errors['last_name'], 'Last name is required');
      expect(errors['address'], 'Address is required');
      expect(errors['location'], 'Location is required');
      expect(errors['zip_code'], 'Zip code is required');
    });

    test('asks for the GST answer only in rupees', () {
      expect(_payment(exempt: '')['gst_exempt'], 'GST exempt status is required');
      expect(_payment(rupees: false, exempt: ''), isEmpty);
    });

    test('asks for GST details only when not exempt', () {
      expect(_payment(gst: ' ')['gst_details'], 'GST details are required');
      expect(_payment(exempt: 'Yes', gst: ''), isEmpty);
    });

    test('requires a job count once assisted search is added', () {
      expect(_payment(assisted: true, jobs: 0)['assisted_job_count'], 'Assisted job count is required');
      expect(_payment(assisted: true, jobs: 2), isEmpty);
    });
  });
}
