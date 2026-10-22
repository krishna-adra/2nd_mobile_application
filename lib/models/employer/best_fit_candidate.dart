import '../common/json_read.dart';
import '../professional/experience.dart';
import '../professional/profile_entries.dart';

const String _kYes = 'Y';
const String _kStrongMatch = 'strong_match';

/// One AI-recommended professional on the Best fit page. The employer sees the
/// public id, not the name (web `Pool_card`).
class BestFitCandidate {
  const BestFitCandidate({
    required this.professionalId,
    this.jobId = '',
    this.about = '',
    this.experience = const [],
    this.skills = const [],
    this.inviteMode = '',
    this.isGreyedOut = false,
    this.isStrongMatch = false,
  });

  factory BestFitCandidate.fromJson(Map<String, dynamic> json) =>
      BestFitCandidate(
        professionalId: readString(json, 'professional_id'),
        jobId: readString(json, 'job_id'),
        about: readString(json, 'about').trim(),
        experience: readList(json['experience'])
            .map(Experience.fromJson)
            .toList(),
        skills: readList(json['skills']).map(Skill.fromJson).toList(),
        inviteMode: readString(json, 'invite_mode'),
        isGreyedOut: readString(json, 'is_greyed_out') == _kYes,
        isStrongMatch: _thumbOf(json) == _kStrongMatch,
      );

  static String _thumbOf(Map<String, dynamic> json) {
    final feedback = json['employer_best_fit_feedback'];
    return feedback is Map<String, dynamic>
        ? readString(feedback, 'thumb_type')
        : '';
  }

  /// Display id such as `2C-PR-204117`.
  final String professionalId;
  final String jobId;
  final String about;
  final List<Experience> experience;
  final List<Skill> skills;

  /// Empty once the invitation to apply has been sent (web `invite_mode`).
  final String inviteMode;

  /// True after a "Not a match" answer; such candidates sink to the end.
  final bool isGreyedOut;

  /// True after a "Strong match" answer.
  final bool isStrongMatch;

  /// The id the backend takes: `2C-PR-204117` -> `204117`.
  String get numericId => professionalId.split('-').last;

  bool get isInvited => inviteMode.isEmpty;

  Experience? get latestExperience =>
      experience.isEmpty ? null : experience.first;

  /// "Harbor Payments - 2020-03 to Present", empty without experience.
  String get experienceLine {
    final job = latestExperience;
    if (job == null) return '';
    final end = job.isCurrent ? 'Present' : job.endDate;
    return '${job.companyName} - ${job.startDate} to $end';
  }

  BestFitCandidate copyWith({
    bool? isGreyedOut,
    bool? isStrongMatch,
    String? inviteMode,
  }) => BestFitCandidate(
    professionalId: professionalId,
    jobId: jobId,
    about: about,
    experience: experience,
    skills: skills,
    inviteMode: inviteMode ?? this.inviteMode,
    isGreyedOut: isGreyedOut ?? this.isGreyedOut,
    isStrongMatch: isStrongMatch ?? this.isStrongMatch,
  );
}
