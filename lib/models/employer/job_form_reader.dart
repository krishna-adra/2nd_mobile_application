import '../../json/employer/post_job_json.dart';
import '../common/json_read.dart';
import 'job_form.dart';

final RegExp _remotePattern = RegExp('remote', caseSensitive: false);
const String _paidFlag = 'Y';
const String _volunteerLabel = 'Volunteer Role';

String _label(List<String> options, String raw) =>
    options.contains(raw) ? raw : '';

String _yesNo(Object? flag) =>
    flag == null || '$flag'.isEmpty ? '' : (flag == 'Y' ? 'Yes' : 'No');

/// Keeps the values of [raw] (comma separated) that exist in [options],
/// matched case-insensitively and returned with the option's own spelling.
List<String> _matching(List<String> options, String raw) {
  final wanted = raw
      .split(',')
      .map((s) => s.trim().toLowerCase())
      .where((s) => s.isNotEmpty)
      .toSet();
  return [
    for (final o in options)
      if (wanted.contains(o.toLowerCase())) o,
  ];
}

List<String> _locations(Map<String, dynamic> json) {
  if (_remotePattern.hasMatch(readString(json, 'workplace_type'))) return [];
  final list = readList(json['location'] ?? json['locations']);
  return [
    for (final loc in list)
      '${readString(loc, 'city')}, ${readString(loc, 'country')}',
  ];
}

/// A [JobForm] from a saved job or draft (web:
/// `convert_response_data_to_job_ui_data`). Values that are not in the
/// option lists are dropped, as in the web.
JobForm jobFormFromBackend(Map<String, dynamic> json, PostJobJson options) {
  final form = JobForm();
  form.id = (json['id'] ?? json['key_id'] ?? '').toString();
  form.aboutCompany = readString(json, 'about_company');
  form.jobTitle = readString(json, 'job_title');
  form.jobOverview = readString(json, 'job_overview');
  form.workplaceType = _label(
    options.workplaceTypes,
    readString(json, 'workplace_type'),
  );
  form.timeCommitment = _label(
    options.timeCommitments,
    readString(json, 'time_commitment'),
  );
  form.locations = _locations(json);
  form.timeZone = _label(options.timeZones, readString(json, 'timezone'));
  form.jobType = _label(options.jobTypes, readString(json, 'job_type'));
  form.workSchedule = _label(
    options.schedules,
    readString(json, 'work_schedule'),
  );
  form.candidateExperience = _label(
    options.candidateExperiences,
    readString(json, 'candidate_experience'),
  );
  form.currency = _label(options.currencies, readString(json, 'currency'));
  final paid = readString(json, 'is_paid');
  form.isPaid = paid.isEmpty
      ? ''
      : (paid == _paidFlag ? kPaidLabel : _volunteerLabel);
  form.annualCompensation = readString(json, 'annual_compensation');

  final duration = readString(json, 'duration').split('-');
  form.durationValue = duration.first;
  form.durationUnit = duration.length > 1
      ? _label(options.durations, duration[1])
      : '';

  form.skills = _matching(options.skills, readString(json, 'skills'));
  final specialisation = readString(json, 'specialisation');
  final known = _matching(options.specialisations, specialisation);
  if (specialisation.isNotEmpty && known.isEmpty) {
    form.specialisation = kOthersLabel;
    form.specialisationOthers = specialisation;
  } else if (known.isNotEmpty) {
    form.specialisation = known.first;
  }
  form.jobDesc = readString(json, 'job_desc');
  form.requiredResume = _yesNo(json['required_resume']);
  form.requiredCoverLetter = _yesNo(json['required_cover_letter']);
  form.receiveNotification = _yesNo(json['receive_notification']);
  form.preScreenQues = [
    for (final q in readList(json['question_list']))
      readString(q, 'custom_pre_screen_ques'),
  ].where((q) => q.isNotEmpty).toList();
  return form;
}
