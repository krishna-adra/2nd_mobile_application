/// Text fields of `/professional_job_apply`, matching what the web's
/// `handle_apply_job` appends to its `FormData` (a missing value is the
/// literal string "null", as `FormData.append(key, null)` produces).
/// The resume and cover letter files are added by the caller. [sil] is the
/// SIL tracking JSON (where the application was made, which resume kind).
const String _kNull = 'null';

Map<String, String> applyFormFields({
  required int jobId,
  required List<({String questionId, String answer})> answers,
  required bool requiresResume,
  required bool requiresCoverLetter,
  String resumeName = '',
  String? resumeFileName,
  bool hasCoverLetterFile = false,
  String? sil,
}) {
  return {
    if (requiresCoverLetter && !hasCoverLetterFile) 'cover_letter': _kNull,
    if (requiresResume && resumeFileName != null) 'resume_name': resumeFileName,
    if (requiresResume && resumeFileName == null) ...{
      'resume': _kNull,
      'resume_name': resumeName.isEmpty ? _kNull : resumeName,
    },
    'status_questions_list': answers.isEmpty ? _kNull : '1',
    for (var i = 0; i < answers.length; i++) ...{
      'questions_list[$i][question_id]': answers[i].questionId,
      'questions_list[$i][answer]': answers[i].answer,
    },
    'job_id': '$jobId',
    'sil': ?sil,
  };
}
