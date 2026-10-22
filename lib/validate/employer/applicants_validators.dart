import '../../models/employer/applicant_filters.dart';
import '../../models/employer/applicant_status.dart';
import '../../models/employer/interview_message.dart';
import '../common/validators.dart';

/// Ports of the web's `validate/employer_applicants.js` and the toasts the
/// applicants pages raise, with their messages.

const String kFilterNeedsJob = 'Job not found';
const String kFilterNeedsOption = 'Please select at least one filter option';
const String kSelectOptionMessage = 'Please select at least one option.';

/// `invite_to_interview_validator`: addressee, subject, message, a schedule
/// choice and, for the link choice, the meeting URL.
FormErrors validateInterviewInvite({
  required String jobId,
  required String professionalId,
  required String email,
  required String subject,
  required String message,
  required InviteSchedule? schedule,
  required String meetingUrl,
}) => {
  if (email.trim().isEmpty) 'email_id': 'Email address is required',
  if (jobId.isEmpty) 'job_id': 'Job ID required',
  if (professionalId.isEmpty) 'professional_id': 'Professional ID required',
  if (message.trim().isEmpty) 'message': 'Message required',
  if (subject.trim().isEmpty) 'subject': 'Subject required',
  if (schedule == null) 'schedule_option': 'Schedule option required',
  if (schedule == InviteSchedule.link && meetingUrl.trim().isEmpty)
    'meeting_url': 'Meeting URL required',
};

/// `update_notes_validator` for saving a note (clearing needs no text).
FormErrors validateApplicantNotes({
  required String jobId,
  required String professionalId,
  required String notes,
}) => {
  if (notes.trim().isEmpty) 'notes': 'Notes are required',
  if (jobId.isEmpty) 'job_id': 'Job ID required',
  if (professionalId.isEmpty) 'professional_id': 'Professional ID required',
};

/// `update_application_status_validator`: a rejection needs feedback.
FormErrors validateApplicationStatus({
  required String jobId,
  required String professionalId,
  required String status,
  required String feedback,
}) => {
  if (jobId.isEmpty) 'job_id': 'Job ID required',
  if (professionalId.isEmpty) 'professional_id': 'Professional ID required',
  if (status.isEmpty) 'status': 'Status required',
  if (status == ApplicantStatus.rejected.requestValue &&
      feedback.trim().isEmpty)
    'feedback': 'Feedback required',
};

/// The filter sheet's toast: a job and at least one skill or city.
String? applicantFilterError({
  required String jobId,
  required ApplicantFilters filters,
}) {
  if (jobId.isEmpty) return kFilterNeedsJob;
  return filters.isEmpty ? kFilterNeedsOption : null;
}

/// `employer_best_fit_feedback_validator`: at least one reason.
FormErrors validateBestFitFeedback(List<String> selectedOptions) => {
  if (selectedOptions.isEmpty) 'selected_options': kSelectOptionMessage,
};

/// `pool_invite_to_apply_validator` for the invitation sent from Best fit.
FormErrors validateInviteToApply({
  required String jobId,
  required String professionalId,
}) => {
  if (jobId.isEmpty) 'job': 'Job ID is required',
  if (professionalId.isEmpty) 'professional_id': 'Professional ID is required',
};

/// First message of [errors], or null when there are none.
String? firstError(FormErrors errors) => errors.values.firstOrNull;
