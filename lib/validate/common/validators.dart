/// Ports of the web app's `validate/*.js` rules, with identical messages.
/// Each validator returns a map of field name to error; empty means valid.
typedef FormErrors = Map<String, String>;

final RegExp _emailRegex = RegExp(
  r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
);
final RegExp _passwordRegex = RegExp(
  r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[^\w\s]).{8,20}$',
);

const String kPasswordRuleMessage =
    'Password must be 8-20 characters long, include at least one uppercase letter, '
    'one lowercase letter, one number, and one special character.';

bool _blank(String? v) => v == null || v.trim().isEmpty;

String? _emailError(String? email, {required String requiredMessage}) {
  if (_blank(email)) return requiredMessage;
  if (!_emailRegex.hasMatch(email!)) return 'Invalid email format';
  return null;
}

String? _passwordError(String? password) {
  if (_blank(password)) return 'Password is required';
  if (!_passwordRegex.hasMatch(password!)) return kPasswordRuleMessage;
  return null;
}

String? _confirmError(String? password, String? confirm) {
  if (_blank(confirm)) return 'Please confirm your password';
  if (password != confirm) return 'Password and Confirm Password do not match';
  return null;
}

FormErrors _compact(Map<String, String?> raw) => {
  for (final e in raw.entries)
    if (e.value != null) e.key: e.value!,
};

FormErrors validateLogin({String? email, String? password}) => _compact({
  'email_id': _emailError(email, requiredMessage: 'Email id is required'),
  'password': _blank(password) ? 'Password is required' : null,
});

FormErrors validateForgotPassword({String? email}) => _compact({
  'email_id': _emailError(email, requiredMessage: 'Email address is required'),
});

FormErrors validateResetPassword({
  String? email,
  String? password,
  String? confirm,
}) => _compact({
  'email_id': _emailError(email, requiredMessage: 'Email address is required'),
  'password': _passwordError(password),
  'confirm_password': _confirmError(password, confirm),
});

FormErrors validateNewUserSignup({
  String? email,
  String? password,
  String? confirm,
  required bool isManual,
  required bool acceptedTerms,
  required bool ageVerified,
}) => _compact({
  'email_id': _emailError(email, requiredMessage: 'Email address is required'),
  if (isManual) 'password': _passwordError(password),
  if (isManual) 'confirm_password': _confirmError(password, confirm),
  'terms_and_conditions': acceptedTerms
      ? null
      : 'You must accept the Terms & Privacy Policy to create an account',
  'age_verification': ageVerified ? null : "You must confirm that you meet the platform's eligibility requirements",
});

FormErrors validateAboutYou({
  String? firstName,
  String? lastName,
  String? location,
  String? phone,
}) => _compact({
  'first_name': _blank(firstName) ? 'First Name is required' : null,
  'last_name': _blank(lastName) ? 'Last Name is required' : null,
  'location': _blank(location)
      ? 'Please choose a city from the dropdown list'
      : null,
  'contact_number': _blank(phone) ? 'Phone number is required' : null,
});

FormErrors validateCareerStory({
  String? yearsOfExperience,
  required List<String> industries,
  required List<String> sectors,
  required List<String> functions,
}) => _compact({
  'years_of_experience': _blank(yearsOfExperience)
      ? 'Years of experience is required'
      : null,
  'industry_sector': industries.isEmpty
      ? 'Please select at least one industry'
      : null,
  'sector': sectors.isEmpty ? 'Please select at least one sector' : null,
  'functional_specification': functions.isEmpty
      ? 'Please select at least one functional role'
      : null,
});
