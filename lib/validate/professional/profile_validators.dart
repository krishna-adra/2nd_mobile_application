import '../common/validators.dart';

/// Ports of web `validate/professional_profile.js`, plus the date checks the
/// profile page runs before saving an experience or education entry.
/// Messages are identical to the web's.
bool _blank(String? v) => v == null || v.trim().isEmpty;

String? _required(String? value, String message) =>
    _blank(value) ? message : null;

FormErrors _compact(Map<String, String?> raw) => {
  for (final e in raw.entries)
    if (e.value != null) e.key: e.value!,
};

const String _kStartInFuture =
    'Start month/year cannot be greater than the current month/year';
const String _kEndInFuture =
    'End month/year cannot be greater than the current month/year';
const String _kStartAfterEnd =
    'Start month/year cannot be greater than the end month/year';

/// `YYYY-MM` for [now], the web's `new Date().toISOString().slice(0, 7)`.
String currentMonth([DateTime? now]) {
  final d = now ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';
}

FormErrors validatePersonalDetails({
  required String? emailId,
  required String? contactNumber,
  required String? countryCode,
  required String? city,
  required String? country,
  required String? yearsOfExperience,
  required String? willingToRelocate,
  required String? jobType,
  required String? sector,
  required String? industrySector,
  required String? locationPreference,
  required String? functionalSpecification,
}) => _compact({
  'email_id': _required(emailId, 'Email ID is required'),
  'contact_number': _required(contactNumber, 'Contact Number is required'),
  'country_code': _required(countryCode, 'Country Code is required'),
  'city': _required(city, 'City is required'),
  'country': _required(country, 'Country is required'),
  'years_of_experience': _required(
    yearsOfExperience,
    'Years of experience is required',
  ),
  'willing_to_relocate': _required(
    willingToRelocate,
    'Willing to relocate is required',
  ),
  'job_type': _required(jobType, 'Job type is required'),
  'sector': _required(sector, 'Sector is required'),
  'industry_sector': _required(industrySector, 'Industry Sector is required'),
  'location_preference': _required(
    locationPreference,
    'Location preference is required',
  ),
  'functional_specification': _required(
    functionalSpecification,
    'Functional specification is required',
  ),
});

FormErrors validateAbout(String? about) =>
    _compact({'about': _required(about, 'About is required')});

FormErrors validatePreferences(String? preferences) => _compact({
  'preferences': _required(preferences, 'Preferences are required'),
});

FormErrors validateExperience({
  required String? jobTitle,
  required String? companyName,
  required String? jobLocation,
  required String? startDate,
  required String? endDate,
  required bool isCurrent,
}) {
  final month = currentMonth();
  final start = startDate ?? '';
  final end = endDate ?? '';
  return _compact({
    'job_title': _required(jobTitle, 'Job Title is required'),
    'company_name': _required(companyName, 'Company Name is required'),
    'job_location': _required(jobLocation, 'Job Location is required'),
    'start_date':
        _required(startDate, 'Start Date is required') ??
        (start.compareTo(month) > 0 ? _kStartInFuture : null),
    'end_date': isCurrent
        ? null
        : _required(endDate, 'End Date is required') ??
              (end.compareTo(month) > 0
                  ? _kEndInFuture
                  : (start.isNotEmpty && start.compareTo(end) > 0
                        ? _kStartAfterEnd
                        : null)),
  });
}

FormErrors validateEducation({
  required String? degreeLevel,
  required String? specialisation,
  required String? instituteName,
  required String? instituteLocation,
  required String? startDate,
  required String? endDate,
}) {
  final start = startDate ?? '';
  final end = endDate ?? '';
  return _compact({
    'degree_level': _required(degreeLevel, 'Degree Level is required'),
    'specialisation': _required(specialisation, 'Field of Study is required'),
    'institute_name': _required(instituteName, 'School Name is required'),
    'institute_location': _required(instituteLocation, 'Location is required'),
    'start_date':
        _required(startDate, 'Start Date is required') ??
        (start.compareTo(currentMonth()) > 0 ? _kStartInFuture : null),
    'end_date':
        _required(endDate, 'End Date is required') ??
        (start.isNotEmpty && start.compareTo(end) > 0 ? _kStartAfterEnd : null),
  });
}

FormErrors validateSkill({required String? name, required String? level}) =>
    _compact({
      'skill_name': _required(name, 'Skill Name is required'),
      'skill_level': _required(level, 'Skill Level is required'),
    });

FormErrors validateLanguage({required String? name, required String? level}) =>
    _compact({
      'language_known': _required(name, 'Language is required'),
      'language_level': _required(level, 'Language Level is required'),
    });

FormErrors validateAdditionalInfo({required String? title}) =>
    _compact({'title': _required(title, 'Title is required')});

FormErrors validateSocialLink({required String? title, required String? url}) =>
    _compact({
      'title': _required(title, 'Title is required'),
      'url': _required(url, 'URL is required'),
    });
