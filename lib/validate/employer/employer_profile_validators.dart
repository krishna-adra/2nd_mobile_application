import '../common/validators.dart';

/// Web `employer_team_add_update_validator` blocks free mail providers.
final RegExp _workEmailRegex = RegExp(
  r'^[a-zA-Z0-9._%+-]+@(?!gmail\.com$|yahoo\.com$|hotmail\.com$|rediffmail\.com$)[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
);

bool _missing(String? value) => value == null || value.isEmpty;

/// Web `organisation_details_validator`.
FormErrors validateOrganisationDetails({
  String? orgType,
  String? sector,
  String? city,
  String? country,
  String? websiteUrl,
}) => {
  if (_missing(orgType)) 'org_type': 'Organization type is required',
  if (_missing(sector)) 'sector': 'Sector is required',
  if (_missing(city)) 'city': 'City is required',
  if (_missing(country)) 'country': 'Country is required',
  if (_missing(websiteUrl)) 'website_url': 'Website URL is required',
};

/// Web `organisation_desc_validator`.
FormErrors validateOrganisationDescription(String? description) => {
  if (description == null || description.trim().isEmpty)
    'org_desc': 'Organization description is required',
};

/// Web `employer_team_add_update_validator`. The email and phone errors use
/// the keys the web does (`phone_number` for a missing contact number).
FormErrors validateTeamMember({
  String? accessType,
  String? countryCode,
  String? email,
  String? firstName,
  String? lastName,
  String? contactNumber,
  String? designation,
}) {
  final errors = <String, String>{};
  if (_missing(accessType)) errors['access_type'] = 'Access type is required';
  if (_missing(countryCode)) {
    errors['country_code'] = 'Country code is required';
  }
  if (_missing(email)) {
    errors['email_id'] = 'Email ID is required';
  } else if (!_workEmailRegex.hasMatch(email!)) {
    errors['email_id'] = 'Please enter a valid email ID';
  }
  if (_missing(firstName)) errors['first_name'] = 'First name is required';
  if (_missing(lastName)) errors['last_name'] = 'Last name is required';
  if (_missing(contactNumber)) {
    errors['phone_number'] = 'Phone Number is required';
  }
  if (_missing(designation)) errors['designation'] = 'Designation is required';
  return errors;
}

/// Web `delete_hiring_team_member_validator`.
FormErrors validateDeleteTeamMember(String? userId) => {
  if (_missing(userId)) 'user_id': 'User ID is required',
};
