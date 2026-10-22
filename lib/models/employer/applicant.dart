import '../common/json_read.dart';
import 'applicant_media.dart';
import 'applicant_status.dart';

/// The backend writes this when a note was never saved.
const String kNoNotes = 'None';

/// One row of the applicants list (`candidates_short_desc`).
class Applicant {
  const Applicant({
    required this.professionalId,
    required this.firstName,
    required this.lastName,
    required this.jobTitle,
    required this.city,
    this.notes = '',
    this.status,
    this.profileImage = '',
  });

  factory Applicant.fromJson(Map<String, dynamic> json) {
    final notes = readString(json, 'custom_notes').trim();
    return Applicant(
      professionalId: readString(json, 'professional_id'),
      firstName: readString(json, 'first_name').trim(),
      lastName: readString(json, 'last_name').trim(),
      jobTitle: readString(json, 'job_title').trim(),
      city: readString(json, 'city').trim(),
      notes: notes == kNoNotes ? '' : notes,
      status: ApplicantStatus.parse(json['application_status']),
      profileImage: applicantPhotoPath(readString(json, 'profile_image')),
    );
  }

  final String professionalId;
  final String firstName;
  final String lastName;
  final String jobTitle;
  final String city;
  final String notes;

  /// CDN path of the profile picture (`profile_image`); empty shows initials.
  final String profileImage;

  /// Null while the list response does not say (see `ApplicantsStore`).
  final ApplicantStatus? status;

  String get fullName => '$firstName $lastName'.trim();

  bool get hasNotes => notes.isNotEmpty;

  /// "PN" for Priya Nair; first letters of the first and last name.
  String get initials {
    final first = firstName.isEmpty ? '' : firstName[0];
    final last = lastName.isEmpty ? '' : lastName[0];
    return '$first$last'.toUpperCase();
  }

  Applicant copyWith({
    ApplicantStatus? status,
    String? notes,
    bool clearStatus = false,
  }) => Applicant(
    professionalId: professionalId,
    firstName: firstName,
    lastName: lastName,
    jobTitle: jobTitle,
    city: city,
    notes: notes ?? this.notes,
    status: clearStatus ? null : (status ?? this.status),
    profileImage: profileImage,
  );
}
