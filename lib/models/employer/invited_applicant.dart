import '../common/json_read.dart';
import '../professional/experience.dart';
import '../professional/profile_entries.dart';

const String _kFromBestFit = 'from BFA';
const String _kApplied = 'applied';

/// A professional the employer invited to apply (`/invited_applicants_view`).
/// The employer sees the public id, as on the web.
class InvitedApplicant {
  const InvitedApplicant({
    required this.professionalId,
    this.about = '',
    this.experience = const [],
    this.skills = const [],
    this.invitedMode = '',
    this.hasApplied = false,
    this.invitedOn = '',
  });

  factory InvitedApplicant.fromJson(Map<String, dynamic> json) =>
      InvitedApplicant(
        professionalId: readString(json, 'professional_id'),
        about: readString(json, 'about').trim(),
        experience: readList(json['experience'])
            .map(Experience.fromJson)
            .toList(),
        skills: readList(json['skills']).map(Skill.fromJson).toList(),
        invitedMode: readString(json, 'invited_mode'),
        hasApplied:
            readString(json, 'applied_status').toLowerCase() == _kApplied,
        invitedOn: shortDate(readString(json, 'invited_on')),
      );

  final String professionalId;
  final String about;
  final List<Experience> experience;
  final List<Skill> skills;

  /// Backend `invited_mode`: "from BFA" or "from pool page".
  final String invitedMode;

  /// True once the professional applied to the job after the invitation.
  final bool hasApplied;

  /// "14 Oct 2026" when the backend sends the invitation date, else empty.
  final String invitedOn;

  bool get isFromBestFit => invitedMode == _kFromBestFit;

  Experience? get latestExperience =>
      experience.isEmpty ? null : experience.first;

  /// "Head of Treasury - Meridian Industries Ltd." or the first words of About.
  String get headline {
    final job = latestExperience;
    if (job == null) return about;
    return [
      job.jobTitle,
      job.companyName,
    ].where((part) => part.isNotEmpty).join(' - ');
  }
}
