import '../common/validators.dart';

/// Ports of the web app's `validate/professional_job.js`, with its messages.

/// Message shown when a feedback sheet is submitted with nothing selected.
const String kSelectOptionMessage = 'Please select at least one option.';

/// Save, unsave and detail calls only need a job id.
FormErrors validateJobId(int? jobId) => {
  if (jobId == null || jobId == 0) 'job_id': 'Job ID is required',
};

/// Error for a feedback sheet submitted with no reason ticked, or null.
String? feedbackOptionsError(List<String> selectedOptions) =>
    selectedOptions.isEmpty ? kSelectOptionMessage : null;

/// Feedback (not interested or good match) needs a job and one reason.
FormErrors validateJobFeedback({
  required int? jobId,
  required List<String> selectedOptions,
}) => {
  ...validateJobId(jobId),
  if (feedbackOptionsError(selectedOptions) != null)
    'selected_options': kSelectOptionMessage,
};

/// Applying (web `apply_job_validator`): every pre-screening question needs
/// an answer; a required resume needs the saved one or a newly chosen file; a
/// required cover letter needs a file.
FormErrors validateApplyJob({
  required int? jobId,
  required bool requiresResume,
  required String existingResume,
  required List<String> answers,
  bool useExistingResume = true,
  bool hasResumeFile = false,
  bool requiresCoverLetter = false,
  bool hasCoverLetter = false,
}) {
  return {
    ...validateJobId(jobId),
    if (requiresResume && useExistingResume && existingResume.isEmpty)
      'user_resume': 'Existing resume is required',
    if (requiresResume && !useExistingResume && !hasResumeFile)
      'resume': 'Resume is required',
    if (requiresCoverLetter && !hasCoverLetter)
      'cover_letter_file': 'Cover letter is required',
    for (var i = 0; i < answers.length; i++)
      if (answers[i].trim().isEmpty) 'question_$i': 'Answer is required',
  };
}
