import '../common/json_read.dart';

/// A named entry with a proficiency level: the common shape of [Skill] and [LanguageSkill].
abstract interface class LevelEntry {
  int get id;
  String get name;
  String get level;
}

/// A skill with its level (web `skills`).
class Skill implements LevelEntry {
  const Skill({required this.id, required this.name, required this.level});

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(
    id: readInt(json, 'id'),
    name: readString(json, 'skill_name'),
    level: readString(json, 'skill_level'),
  );

  @override
  final int id;
  @override
  final String name;
  @override
  final String level;
}

/// A language with proficiency (web `languages`).
class LanguageSkill implements LevelEntry {
  const LanguageSkill({
    required this.id,
    required this.name,
    required this.level,
  });

  factory LanguageSkill.fromJson(Map<String, dynamic> json) => LanguageSkill(
    id: readInt(json, 'id'),
    name: readString(json, 'language_known').isEmpty
        ? readString(json, 'language')
        : readString(json, 'language_known'),
    level: readString(json, 'language_level'),
  );

  @override
  final int id;
  @override
  final String name;
  @override
  final String level;
}

/// A free-form titled note (web `additional_info`).
class AdditionalInfo {
  const AdditionalInfo({
    required this.id,
    required this.title,
    required this.description,
  });

  factory AdditionalInfo.fromJson(Map<String, dynamic> json) => AdditionalInfo(
    id: readInt(json, 'id'),
    title: readString(json, 'title'),
    description: readString(json, 'description'),
  );

  final int id;
  final String title;
  final String description;
}

/// A named link such as LinkedIn (web `social_link`).
class SocialLink {
  const SocialLink({required this.id, required this.title, required this.url});

  factory SocialLink.fromJson(Map<String, dynamic> json) => SocialLink(
    id: readInt(json, 'id'),
    title: readString(json, 'title'),
    url: readString(json, 'url'),
  );

  final int id;
  final String title;
  final String url;
}
