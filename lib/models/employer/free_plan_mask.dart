import 'applicant.dart';
import 'applicant_detail.dart';

/// Placeholders shown instead of candidate data on the Free plan (web
/// `applicantsConstants.js`). The real values never reach the widget tree.
const String kMaskedName = 'Candidate Name';
const String kMaskedEmail = 'candidate@example.com';
const String kMaskedPhone = '+00 0000000000';
const String kMaskedLocation = 'City Name';
const String kMaskedJobTitle = 'Job Title';
const String kMaskedResumeFile = 'resume.pdf';
const String kMaskedCoverLetterFile = 'cover-letter.pdf';

final RegExp _freePlan = RegExp('free', caseSensitive: false);

/// Web `is_free_pricing_plan`: the pricing category contains "free".
bool isFreePricingPlan(String? pricingCategory) =>
    _freePlan.hasMatch(pricingCategory ?? '');

extension ApplicantFreePlanMask on Applicant {
  /// The row with name, job title and city replaced by placeholders.
  Applicant masked() => Applicant(
    professionalId: professionalId,
    firstName: kMaskedName,
    lastName: '',
    jobTitle: kMaskedJobTitle,
    city: kMaskedLocation,
    notes: notes,
    status: status,
  );
}

extension ApplicantDetailFreePlanMask on ApplicantDetail {
  /// The profile with identity and contact details replaced by placeholders
  /// and the document paths removed (the resume and cover letter stay locked).
  ApplicantDetail masked() => ApplicantDetail(
    professionalId: professionalId,
    jobId: jobId,
    firstName: kMaskedName,
    lastName: '',
    email: kMaskedEmail,
    phone: kMaskedPhone,
    city: kMaskedLocation,
    about: about,
    preferences: preferences,
    experience: experience,
    education: education,
    skills: skills,
    languages: languages,
    resumeName: resumeName.isEmpty ? '' : kMaskedResumeFile,
    coverLetterName: coverLetterName.isEmpty ? '' : kMaskedCoverLetterFile,
    status: status,
    isInvited: isInvited,
    notes: notes,
  );
}
