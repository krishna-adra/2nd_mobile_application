import '../common/html_text.dart';
import '../common/json_read.dart';

final RegExp _permanent = RegExp('permanent', caseSensitive: false);
const String _yes = 'Y';
const String _durationNone = 'Select';

/// A job post as the employer's "Job details" page shows it
/// (`/get_job_post`, web: the job preview step).
class HomeJobDetail {
  const HomeJobDetail({
    required this.id,
    required this.title,
    this.aboutCompany = '',
    this.overview = '',
    this.workplaceType = '',
    this.locations = const [],
    this.jobType = '',
    this.timeCommitment = '',
    this.duration = '',
    this.workSchedule = '',
    this.timeZone = '',
    this.candidateExperience = '',
    this.isPaid = true,
    this.compensation = '',
    this.skills = const [],
    this.specialisation = const [],
    this.description = '',
    this.requiresResume = false,
    this.requiresCoverLetter = false,
    this.sendsNotification = false,
    this.questions = const [],
  });

  factory HomeJobDetail.fromJson(Map<String, dynamic> json) {
    final isRemote = RegExp(
      'remote',
      caseSensitive: false,
    ).hasMatch(readString(json, 'workplace_type'));
    final locations = readList(json['location'] ?? json['locations'])
        .map(
          (place) =>
              '${readString(place, 'city')}, ${readString(place, 'country')}',
        )
        .toList();
    final jobType = readString(json, 'job_type');
    return HomeJobDetail(
      id: readString(json, 'id'),
      title: readString(json, 'job_title'),
      aboutCompany: readString(json, 'about_company'),
      overview: readString(json, 'job_overview'),
      workplaceType: readString(json, 'workplace_type'),
      locations: isRemote ? const [] : locations,
      jobType: jobType,
      timeCommitment: readString(json, 'time_commitment'),
      duration: _permanent.hasMatch(jobType)
          ? ''
          : _durationText(readString(json, 'duration')),
      workSchedule: readString(json, 'work_schedule'),
      timeZone: readString(json, 'timezone').isEmpty
          ? readString(json, 'time_zone')
          : readString(json, 'timezone'),
      candidateExperience: readString(json, 'candidate_experience'),
      isPaid: readString(json, 'is_paid') != 'N',
      compensation: _compensation(json),
      skills: _commaList(readString(json, 'skills')),
      specialisation: _commaList(readString(json, 'specialisation')),
      description: htmlToPlainText(readString(json, 'job_desc')),
      requiresResume: readString(json, 'required_resume') == _yes,
      requiresCoverLetter: readString(json, 'required_cover_letter') == _yes,
      sendsNotification: readString(json, 'receive_notification') == _yes,
      questions: readList(json['question_list'])
          .map((q) => readString(q, 'custom_pre_screen_ques'))
          .where((q) => q.isNotEmpty)
          .toList(),
    );
  }

  final String id;
  final String title;
  final String aboutCompany;
  final String overview;
  final String workplaceType;

  /// "City, Country" lines; empty for remote jobs.
  final List<String> locations;
  final String jobType;
  final String timeCommitment;

  /// "3 Months"; empty for permanent roles.
  final String duration;
  final String workSchedule;
  final String timeZone;
  final String candidateExperience;
  final bool isPaid;

  /// "INR 60 - 80 lakh" style text; empty when the post states none.
  final String compensation;
  final List<String> skills;
  final List<String> specialisation;

  /// The description as plain text (the backend sends editor HTML).
  final String description;
  final bool requiresResume;
  final bool requiresCoverLetter;
  final bool sendsNotification;
  final List<String> questions;

  /// Backend "3-Months" -> "3 Months".
  static String _durationText(String raw) {
    final parts = raw.split('-');
    if (parts.length < 2 || parts.last == _durationNone || parts.last.isEmpty) {
      return '';
    }
    return '${parts.first} ${parts.sublist(1).join('-')}';
  }

  static String _compensation(Map<String, dynamic> json) {
    final currency = readString(json, 'currency');
    final annual = readString(json, 'annual_compensation');
    if (currency.isNotEmpty && annual.isNotEmpty) return '$currency $annual';
    final min = readString(json, 'salary_min');
    final max = readString(json, 'salary_max');
    if (currency.isNotEmpty && min.isNotEmpty && max.isNotEmpty) {
      return '$currency $min - $max';
    }
    return '';
  }

  static List<String> _commaList(String raw) =>
      raw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
}
