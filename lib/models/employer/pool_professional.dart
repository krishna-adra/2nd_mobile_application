import '../common/json_read.dart';
import '../professional/education.dart';
import '../professional/experience.dart';
import '../professional/profile_entries.dart';

const String _kYes = 'Yes';

/// One professional in the employer talent pool (web `Pool_card`). The list
/// carries a summary; the full profile (`/on_click_load_more`) adds education,
/// preferences, languages and every experience, combined with [merge].
class PoolProfessional {
  const PoolProfessional({
    required this.professionalId,
    this.about = '',
    this.location = '',
    this.locationPreference = '',
    this.willingToRelocate = '',
    this.yearsOfExperience = 0,
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.languages = const [],
    this.preferences = '',
    this.rankingScore = 0,
  });

  factory PoolProfessional.fromJson(Map<String, dynamic> json) =>
      PoolProfessional(
        professionalId: readString(json, 'professional_id'),
        about: readString(json, 'about').trim(),
        location: readString(json, 'location'),
        locationPreference: readString(json, 'location_preference'),
        willingToRelocate: readString(json, 'willing_to_relocate'),
        yearsOfExperience: readInt(json, 'yrs_of_experience'),
        experience: readList(json['experience'])
            .map(Experience.fromJson)
            .toList(),
        education: readList(json['education']).map(Education.fromJson).toList(),
        skills: readList(json['skills']).map(Skill.fromJson).toList(),
        languages: readList(json['languages'])
            .map(LanguageSkill.fromJson)
            .toList(),
        preferences: readString(json, 'preferences').trim(),
        rankingScore: double.tryParse(readString(json, 'ranking_score')) ?? 0,
      );

  /// Display id such as `2C-PR-104518`.
  final String professionalId;
  final String about;
  final String location;
  final String locationPreference;
  final String willingToRelocate;
  final int yearsOfExperience;
  final List<Experience> experience;
  final List<Education> education;
  final List<Skill> skills;
  final List<LanguageSkill> languages;
  final String preferences;

  /// Match score from 0 to 1, sent only for text searches.
  final double rankingScore;

  /// The id the invite and share endpoints take: the part after the last dash.
  String get numericId => professionalId.split('-').last;

  Experience? get latestExperience => experience.firstOrNull;

  String get headline {
    final title = latestExperience?.jobTitle ?? '';
    return title.isEmpty ? 'Professional' : title;
  }

  String get company => latestExperience?.companyName ?? '';

  /// "87%" for a text search match, empty when there is no score.
  String get rankingLabel =>
      rankingScore <= 0 ? '' : '${(rankingScore * 100).round()}%';

  /// "22 years experience", empty when unknown.
  String get experienceLabel {
    if (yearsOfExperience <= 0) return '';
    return '$yearsOfExperience ${yearsOfExperience > 1 ? 'years' : 'year'} experience';
  }

  /// "Willing to relocate" / "Not relocating", empty when not given.
  String get relocateLabel {
    if (willingToRelocate.isEmpty) return '';
    return willingToRelocate == _kYes
        ? 'Willing to relocate'
        : 'Not relocating';
  }

  /// Keeps this list summary and adds the sections only the full profile has.
  PoolProfessional merge(PoolProfessional detail) => PoolProfessional(
    professionalId: professionalId,
    about: detail.about.isEmpty ? about : detail.about,
    location: location.isEmpty ? detail.location : location,
    locationPreference: locationPreference.isEmpty
        ? detail.locationPreference
        : locationPreference,
    willingToRelocate: willingToRelocate.isEmpty
        ? detail.willingToRelocate
        : willingToRelocate,
    yearsOfExperience: yearsOfExperience > 0
        ? yearsOfExperience
        : detail.yearsOfExperience,
    experience: detail.experience.isEmpty ? experience : detail.experience,
    education: detail.education,
    skills: detail.skills.isEmpty ? skills : detail.skills,
    languages: detail.languages,
    preferences: detail.preferences,
    rankingScore: rankingScore,
  );
}
