import 'job_form.dart';
import 'job_modes.dart';

const String _yes = 'Y';
const String _no = 'N';
const String _statusOpened = 'opened';
const String _statusDrafted = 'drafted';
const String _permanentDuration = '0-Select';

/// Keys the draft endpoint receives per step (web:
/// `employer_auto_draft_sending_keys_bys_steps`).
const Map<PostStage, List<String>> kDraftKeys = {
  PostStage.basics: [
    'key_id',
    'job_status',
    'job_title',
    'job_overview',
    'about_company',
    'workplace_type',
    'work_schedule',
    'time_commitment',
    'locations',
    'time_zone',
    'job_type',
    'duration',
    'candidate_experience',
    'currency',
    'salary_min',
    'salary_max',
    'is_paid',
    'annual_compensation',
  ],
  PostStage.skills: [
    'key_id',
    'job_status',
    'skills',
    'specialisation',
    'job_desc',
  ],
  PostStage.questions: [
    'key_id',
    'job_status',
    'required_resume',
    'required_cover_letter',
    'receive_notification',
    'pre_screen_ques',
  ],
};

String _yn(String yesNo) => yesNo == kYesLabel ? _yes : _no;

/// "Mumbai, India" -> `{city, country}` (web: split on the comma).
Map<String, String> _splitLocation(String location) {
  final parts = location.split(',').map((s) => s.trim()).toList();
  return {'city': parts.first, 'country': parts.length > 1 ? parts[1] : ''};
}

Object _keyOf(String id) => int.tryParse(id) ?? id;

/// The request body for a job (web: `convert_job_ui_data_to_request_payload`).
/// With [drafting] the job is sent as a draft; otherwise it is opened, and
/// [mode] decides how the saved record is referenced.
Map<String, dynamic> buildJobPayload(
  JobForm form, {
  required PostMode mode,
  bool drafting = false,
}) {
  final payload = <String, dynamic>{
    'job_title': form.jobTitle,
    'job_overview': form.jobOverview,
    'about_company': form.aboutCompany,
    'workplace_type': form.workplaceType,
    'time_commitment': form.timeCommitment,
    'time_zone': form.timeZone,
    'job_type': form.jobType,
    'work_schedule': form.workSchedule,
    'candidate_experience': form.candidateExperience,
    'currency': form.currency,
    'salary_min': '',
    'salary_max': '',
    'annual_compensation': form.annualCompensation,
    'is_paid': form.isPaidRole ? _yes : _no,
    'locations': [for (final l in form.locations) _splitLocation(l)],
    'duration': form.isPermanent
        ? _permanentDuration
        : '${form.durationValue}-${form.durationUnit}',
    'skills': form.skills.join(','),
    'specialisation': form.specialisationLabel,
    'job_desc': form.jobDesc,
    'required_resume': _yn(form.requiredResume),
    'required_cover_letter': _yn(form.requiredCoverLetter),
    'receive_notification': _yn(form.receiveNotification),
    'pre_screen_ques': [
      for (final q in form.preScreenQues)
        {'custom_pre_screen_ques': q, 'id': '0'},
    ],
    'is_active': _yes,
    'required_subcontract': '',
    'required_background_check': '',
  };
  if (drafting) {
    payload['job_status'] = _statusDrafted;
    payload['key_id'] = form.id.isEmpty ? 0 : _keyOf(form.id);
    return payload;
  }
  payload['job_status'] = _statusOpened;
  switch (mode) {
    case PostMode.newJob:
      if (form.id.isNotEmpty) payload['key_id'] = _keyOf(form.id);
    case PostMode.template:
      payload['from_draft'] = _no;
    case PostMode.draft:
      payload['key_id'] = form.id.isEmpty ? '' : _keyOf(form.id);
      payload['from_draft'] = _yes;
  }
  return payload;
}

/// The auto-save body of [stage]: only that step's keys, plus `step`
/// (1 = basics, 2 = skills, 3 = questions). The last step is sent as opened,
/// exactly like the web's step four.
Map<String, dynamic> buildDraftPayload(
  JobForm form, {
  required PostStage stage,
  required PostMode mode,
}) {
  final full = buildJobPayload(
    form,
    mode: mode,
    drafting: stage != PostStage.questions,
  );
  final keys = kDraftKeys[stage] ?? const [];
  // A key the web leaves undefined (no `key_id` yet) is not sent at all.
  return {for (final key in keys) if (full.containsKey(key)) key: full[key], 'step': stage.index};
}
