import '../common/validators.dart';

final RegExp _emailRegex = RegExp(
  r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
);
final RegExp _passwordRegex = RegExp(
  r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[^\w\s]).{8,20}$',
);

bool _blank(String? value) => value == null || value.trim().isEmpty;

FormErrors _compact(Map<String, String?> raw) => {
  for (final e in raw.entries)
    if (e.value != null) e.key: e.value!,
};

String? _emailError(String? email) {
  if (_blank(email)) return 'Email address is required';
  return _emailRegex.hasMatch(email!) ? null : 'Invalid email format';
}

String? _passwordError(String? password) {
  if (_blank(password)) return 'Password is required';
  return _passwordRegex.hasMatch(password!) ? null : kPasswordRuleMessage;
}

String? _confirmError(String? password, String? confirm) {
  if (_blank(confirm)) return 'Please confirm your password';
  return password == confirm
      ? null
      : 'Password and Confirm Password do not match';
}

/// Web `NewEmployerPartnerSignupValidation`: signup step 1.
FormErrors validateEmployerAccount({
  String? email,
  String? organizationName,
  String? password,
  String? confirm,
  required bool acceptedTerms,
}) => _compact({
  'email_id': _emailError(email),
  'organization_name': _blank(organizationName)
      ? 'Organization name is required'
      : null,
  'password': _passwordError(password),
  'confirm_password': _confirmError(password, confirm),
  'terms_and_conditions': acceptedTerms
      ? null
      : 'You must accept the Terms & Privacy Policy to create an account',
});

/// Web `EmployerAccountDetailsValidation`: signup step 2. [location] is the
/// city chosen from the suggestions, [phone] the number without country code.
FormErrors validateEmployerDetails({
  String? firstName,
  String? lastName,
  String? designation,
  String? industry,
  String? organizationType,
  String? website,
  String? location,
  String? phone,
}) => _compact({
  'first_name': _blank(firstName) ? 'First Name is required' : null,
  'last_name': _blank(lastName) ? 'Last Name is required' : null,
  'designation': _blank(designation) ? 'Designation is required' : null,
  'industry': _blank(industry) ? 'Please select an industry' : null,
  'organization_type': _blank(organizationType)
      ? 'Please select a partner type'
      : null,
  'website': _blank(website) ? 'Website is required' : null,
  'location': _blank(location)
      ? 'Please choose a city from the dropdown list'
      : null,
  'contact_number': _blank(phone) ? 'Phone number is required' : null,
});
