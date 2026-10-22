import '../common/validators.dart';

/// Ports of the web app's `validate/employer_home.js`, with its messages.

const String kJobIdRequired = 'Job ID is required';
const String kJobStatusRequired = 'Job status is required';
const String kRoleRequired = 'Role is required';
const String kCandidateRequired =
    'At least one candidate is required when role is filled';
const String kFeedbackRequired = 'Feedback is required';
const String kEmployerIdRequired = 'Employer ID is required';
const String kAssigneeRequired = 'Assignee is required';
const String kAssignConfirmationRequired = 'Assigning confirmation is required';

bool _blank(String? value) => value == null || value.trim().isEmpty;

/// Loading the job list needs a status (web `get_home_data_validator`).
FormErrors validateHomeData({required String jobStatus}) => {
  if (_blank(jobStatus)) 'job_status': kJobStatusRequired,
};

/// Pausing or reopening a job (web `update_pause_open_jobs_validator`).
FormErrors validateJobStatusChange({
  required String jobId,
  required String jobStatus,
}) => {
  if (_blank(jobId)) 'job_id': kJobIdRequired,
  if (_blank(jobStatus)) 'job_status': kJobStatusRequired,
};

/// Listing the applicants who can be marked hired when closing a job
/// (web `get_close_job_candidate_list_validator`) and deleting a closed job.
FormErrors validateJobId(String jobId) => {
  if (_blank(jobId)) 'job_id': kJobIdRequired,
};

/// Closing a job (web `update_close_jobs_validator`). [isRoleFilled] is the
/// backend flag `Y` or `N`, empty when unanswered.
FormErrors validateCloseJob({
  required String jobId,
  required String isRoleFilled,
  required List<String> candidateIds,
  required String feedback,
}) {
  return {
    if (_blank(jobId)) 'job_id': kJobIdRequired,
    if (_blank(isRoleFilled)) 'role': kRoleRequired,
    if (isRoleFilled == 'Y' && candidateIds.isEmpty)
      'candidates': kCandidateRequired,
    if (_blank(feedback)) 'feedback': kFeedbackRequired,
  };
}

/// Handing a job to another user (web `assign_job_validator`).
FormErrors validateAssignJob({
  required String jobId,
  required String employerId,
  required String jobStatus,
  required String userId,
  required bool isConfirmed,
}) {
  return {
    if (_blank(jobId)) 'job_id': kJobIdRequired,
    if (_blank(employerId)) 'employer_id': kEmployerIdRequired,
    if (_blank(jobStatus)) 'job_status': kJobStatusRequired,
    if (_blank(userId)) 'assign_to': kAssigneeRequired,
    if (!isConfirmed) 'assigning_confirmation': kAssignConfirmationRequired,
  };
}
