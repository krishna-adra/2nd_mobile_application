import '../common/json_read.dart';

/// Role name the backend gives the account owner.
const String kOwnerRole = 'OWNER';
const String kAdminRole = 'employer_sub_admin';
const String kRecruiterRole = 'recruiter';
const String _kDefaultLogoName = 'default_profile_picture';
const String _kBasicPlan = 'Basic';
const String _kExpressPlan = 'Express';

/// A person on the employer's hiring team (`hiring_team` of the profile).
class HiringMember {
  const HiringMember({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.designation,
    required this.countryCode,
    required this.phoneNumber,
    required this.email,
    required this.roleName,
    required this.managedPosts,
  });

  factory HiringMember.fromJson(Map<String, dynamic> json) => HiringMember(
    userId: readString(json, 'user_id'),
    firstName: readString(json, 'first_name'),
    lastName: readString(json, 'last_name'),
    designation: readString(json, 'title'),
    countryCode: readString(json, 'country_code').replaceAll('+', '').trim(),
    phoneNumber: readString(json, 'phone_number'),
    email: readString(json, 'email_id'),
    roleName: readString(json, 'role_name'),
    managedPosts: readInt(json, 'assigned_jobs_count'),
  );

  final String userId;
  final String firstName;
  final String lastName;
  final String designation;

  /// Digits only, without the plus sign.
  final String countryCode;
  final String phoneNumber;
  final String email;

  /// `OWNER`, `employer_sub_admin` or `recruiter`.
  final String roleName;
  final int managedPosts;

  String get fullName => '$firstName $lastName'.trim();

  bool get isOwner => roleName == kOwnerRole;

  /// "Owner access", "Admin access" or "Recruiter access".
  String get accessLabel => switch (roleName) {
    kOwnerRole => 'Owner access',
    kAdminRole => 'Admin access',
    kRecruiterRole => 'Recruiter access',
    _ => '',
  };

  /// "+91 98450 11204".
  String get phoneLabel => [
    if (countryCode.isNotEmpty) '+$countryCode',
    phoneNumber,
  ].where((p) => p.isNotEmpty).join(' ');
}

/// The organisation profile (`/employer_profile_dashboard`).
class EmployerOrgProfile {
  const EmployerOrgProfile({
    required this.companyName,
    required this.logo,
    required this.pricingCategory,
    required this.website,
    required this.orgType,
    required this.city,
    required this.country,
    required this.sector,
    required this.description,
    required this.team,
  });

  factory EmployerOrgProfile.fromJson(Map<String, dynamic> json) =>
      EmployerOrgProfile(
        companyName: readString(json, 'company_name'),
        logo: readString(json, 'profile_image'),
        pricingCategory: readString(json, 'pricing_category'),
        website: readString(json, 'website_url'),
        orgType: readString(json, 'org_type'),
        city: readString(json, 'city'),
        country: readString(json, 'country'),
        sector: readString(json, 'sector'),
        description: readString(json, 'company_description').trim(),
        team: readList(json['hiring_team']).map(HiringMember.fromJson).toList(),
      );

  final String companyName;

  /// CDN path of the logo; empty or the default picture when none was set.
  final String logo;
  final String pricingCategory;
  final String website;
  final String orgType;
  final String city;
  final String country;
  final String sector;
  final String description;
  final List<HiringMember> team;

  bool get hasLogo => logo.isNotEmpty && !logo.contains(_kDefaultLogoName);

  /// "Pune, India".
  String get location => [city, country].where((p) => p.isNotEmpty).join(', ');

  /// The web shows the Basic plan as "Express".
  String get planLabel =>
      pricingCategory == _kBasicPlan ? _kExpressPlan : pricingCategory;

  /// First letters of the first two words of the name: "NL".
  String get initials {
    final words = companyName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2);
    final value = words.map((w) => w[0]).join().toUpperCase();
    return value.isEmpty ? '2C' : value;
  }

  EmployerOrgProfile copyWith({String? logo}) => EmployerOrgProfile(
    companyName: companyName,
    logo: logo ?? this.logo,
    pricingCategory: pricingCategory,
    website: website,
    orgType: orgType,
    city: city,
    country: country,
    sector: sector,
    description: description,
    team: team,
  );
}
