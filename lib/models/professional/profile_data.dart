import 'education.dart';
import 'experience.dart';
import '../common/json_read.dart';
import 'profile_entries.dart';

/// `/professional_profile_dashboard` payload: personal details plus every
/// profile section.
class ProfileData {
  const ProfileData({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.contactNumber,
    required this.countryCode,
    required this.city,
    required this.country,
    required this.gender,
    required this.profileImage,
    required this.pricingCategory,
    required this.profilePercentage,
    required this.yearsOfExperience,
    required this.willingToRelocate,
    required this.jobType,
    required this.sector,
    required this.industrySector,
    required this.locationPreference,
    required this.functionalSpecification,
    required this.modeOfCommunication,
    required this.about,
    required this.preferences,
    required this.resumeName,
    required this.resumeUploadDate,
    this.resumeParseError = '',
    required this.videoName,
    required this.experience,
    required this.education,
    required this.skills,
    required this.languages,
    required this.additionalInfo,
    required this.socialLinks,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    firstName: readString(json, 'first_name'),
    lastName: readString(json, 'last_name'),
    email: readString(json, 'email_id'),
    contactNumber: readString(json, 'contact_number'),
    countryCode: readString(json, 'country_code'),
    city: readString(json, 'city'),
    country: readString(json, 'country'),
    gender: readString(json, 'gender'),
    profileImage: readString(json, 'profile_image'),
    pricingCategory: readString(json, 'pricing_category'),
    profilePercentage: readInt(json, 'profile_percentage'),
    yearsOfExperience: readInt(json, 'years_of_experience'),
    willingToRelocate: readString(json, 'willing_to_relocate'),
    jobType: readString(json, 'job_type'),
    sector: readString(json, 'sector'),
    industrySector: readString(json, 'industry_sector'),
    locationPreference: readString(json, 'location_preference'),
    functionalSpecification: readString(json, 'functional_specification'),
    modeOfCommunication: readString(json, 'mode_of_communication'),
    about: readString(json, 'about'),
    preferences: readString(json, 'preferences'),
    resumeName: readString(json, 'resume_name'),
    resumeUploadDate: shortDate(readString(json, 'resume_upload_date')),
    resumeParseError: readString(json, 'resume_parse_error'),
    videoName: readString(json, 'video_name'),
    experience: readList(json['experience']).map(Experience.fromJson).toList(),
    education: readList(json['education']).map(Education.fromJson).toList(),
    skills: readList(json['skills']).map(Skill.fromJson).toList(),
    languages: readList(json['languages']).map(LanguageSkill.fromJson).toList(),
    additionalInfo: readList(json['additional_info'])
        .map(AdditionalInfo.fromJson)
        .toList(),
    socialLinks: readList(json['social_link'])
        .map(SocialLink.fromJson)
        .toList(),
  );

  final String firstName;
  final String lastName;
  final String email;
  final String contactNumber;
  final String countryCode;
  final String city;
  final String country;
  final String gender;
  final String profileImage;
  final String pricingCategory;
  final int profilePercentage;
  final int yearsOfExperience;
  final String willingToRelocate;
  final String jobType;
  final String sector;
  final String industrySector;
  final String locationPreference;
  final String functionalSpecification;
  final String modeOfCommunication;
  final String about;
  final String preferences;
  final String resumeName;
  final String resumeUploadDate;

  /// Server message when the uploaded resume could not be parsed (empty if fine).
  final String resumeParseError;
  final String videoName;
  final List<Experience> experience;
  final List<Education> education;
  final List<Skill> skills;
  final List<LanguageSkill> languages;
  final List<AdditionalInfo> additionalInfo;
  final List<SocialLink> socialLinks;

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final a = firstName.isEmpty ? '' : firstName[0];
    final b = lastName.isEmpty ? '' : lastName[0];
    final value = '$a$b'.toUpperCase();
    return value.isEmpty ? '2C' : value;
  }

  /// What to add next to raise the percentage, for the strength bar.
  String get nextStepHint {
    if (profilePercentage >= 100) return 'Your profile is complete.';
    final missing = [
      if (experience.isEmpty) 'experience',
      if (education.isEmpty) 'education',
      if (skills.isEmpty) 'skills',
      if (about.isEmpty) 'an about summary',
      if (languages.isEmpty) 'languages',
    ];
    if (missing.isEmpty) {
      return 'Keep your details up to date to stay discoverable.';
    }
    return 'Add ${missing.take(2).join(' and ')} to improve your profile.';
  }

  /// "Chennai, India".
  String get location => [city, country].where((p) => p.isNotEmpty).join(', ');

  /// "+91 98765 43210", or empty when no number is saved.
  String get phone =>
      contactNumber.isEmpty ? '' : '$countryCode $contactNumber'.trim();
}
