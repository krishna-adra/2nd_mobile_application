import '../common/json_read.dart';
import '../professional/education.dart';
import '../professional/experience.dart';
import '../professional/profile_entries.dart';
import 'applicant.dart' show kNoNotes;
import 'applicant_media.dart';
import 'applicant_status.dart';

const String _kYes = 'Y';

/// One applicant's full profile for one job (`/get_selected_professional_detail`).
class ApplicantDetail {
  const ApplicantDetail({
    required this.professionalId,
    required this.jobId,
    required this.firstName,
    required this.lastName,
    this.email = '',
    this.phone = '',
    this.city = '',
    this.about = '',
    this.preferences = '',
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.languages = const [],
    this.resumeName = '',
    this.coverLetterName = '',
    this.resumePath = '',
    this.coverLetterPath = '',
    this.profileImage = '',
    this.status,
    this.isInvited = false,
    this.notes = '',
  });

  factory ApplicantDetail.fromJson(Map<String, dynamic> json) {
    final code = readString(json, 'country_code').trim();
    final number = readString(json, 'contact_number').trim();
    return ApplicantDetail(
      professionalId: readString(json, 'professional_id'),
      jobId: readString(json, 'job_id'),
      firstName: readString(json, 'first_name').trim(),
      lastName: readString(json, 'last_name').trim(),
      email: readString(json, 'email_id').trim(),
      phone: number.isEmpty ? '' : '$code $number'.trim(),
      city: readString(json, 'city').trim(),
      about: readString(json, 'about').trim(),
      preferences: readString(json, 'preferences').trim(),
      experience: readList(json['experience'])
          .map(Experience.fromJson)
          .toList(),
      education: readList(json['education']).map(Education.fromJson).toList(),
      skills: readList(json['skills']).map(Skill.fromJson).toList(),
      languages: readList(json['languages'])
          .map(LanguageSkill.fromJson)
          .toList(),
      resumeName: _fileName(readString(json, 'resume_name')),
      coverLetterName: _fileName(readString(json, 'cover_letter_name')),
      resumePath: applicantDocumentPath(readString(json, 'resume_name')),
      coverLetterPath: applicantDocumentPath(readString(json, 'cover_letter_name')),
      profileImage: applicantPhotoPath(readString(json, 'profile_image')),
      status: ApplicantStatus.parse(json['application_status']),
      isInvited: readString(json, 'invite_to_interview') == _kYes,
      notes: _notes(readString(json, 'custom_notes')),
    );
  }

  final String professionalId;
  final String jobId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String about;
  final String preferences;
  final List<Experience> experience;
  final List<Education> education;
  final List<Skill> skills;
  final List<LanguageSkill> languages;

  /// File name of the resume, empty when none was uploaded.
  final String resumeName;
  final String coverLetterName;

  /// Full CDN paths of the documents, empty when none (see [applicantDocumentUrl]).
  final String resumePath;
  final String coverLetterPath;

  /// CDN path of the profile picture (`profile_image`); empty shows initials.
  final String profileImage;
  final ApplicantStatus? status;

  /// True once an interview invitation was sent for this job.
  final bool isInvited;
  final String notes;

  String get fullName => '$firstName $lastName'.trim();

  String get initials =>
      '${firstName.isEmpty ? '' : firstName[0]}${lastName.isEmpty ? '' : lastName[0]}'
          .toUpperCase();

  /// Latest role, shown under the name.
  String get headline => experience.isEmpty ? '' : experience.first.jobTitle;

  bool get hasNotes => notes.isNotEmpty;

  ApplicantDetail copyWith({
    ApplicantStatus? status,
    bool? isInvited,
    String? notes,
  }) => ApplicantDetail(
    professionalId: professionalId,
    jobId: jobId,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phone: phone,
    city: city,
    about: about,
    preferences: preferences,
    experience: experience,
    education: education,
    skills: skills,
    languages: languages,
    resumeName: resumeName,
    coverLetterName: coverLetterName,
    resumePath: resumePath,
    coverLetterPath: coverLetterPath,
    profileImage: profileImage,
    status: status ?? this.status,
    isInvited: isInvited ?? this.isInvited,
    notes: notes ?? this.notes,
  );

  static String _notes(String raw) => raw.trim() == kNoNotes ? '' : raw.trim();

  /// The backend sends a folder path when no file exists; keep only real files.
  static String _fileName(String path) {
    final file = applicantDocumentPath(path);
    return file.isEmpty ? '' : file.split('/').last;
  }
}
