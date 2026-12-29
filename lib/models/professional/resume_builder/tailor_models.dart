import '../../common/json_read.dart';

List<String> _strings(Object? value) =>
    (value is List ? value : const []).map((e) => e.toString()).toList();

/// Card types Navi shows while customising a resume for a job.
const List<String> kTailorCardTypes = [
  'tailor_source',
  'tailor_choice',
  'tailor_jobs',
  'tailor_job_search',
  'tailor_domain',
  'tailor_domain_gap',
  'tailor_step',
  'tailored_resume',
  'tailor_replace',
  'tailor_mismatch',
  'tailor_cancelled',
  'tailor_missing_sections',
  'tailor_missing_input',
  'tailor_missing_review',
];

/// Card types of Add Missing Requirements (typed answers belong to them).
const List<String> kTailorMissingCardTypes = [
  'tailor_missing_sections',
  'tailor_missing_input',
  'tailor_missing_review',
];

bool isTailorCard(Map<String, dynamic>? card) =>
    card != null && kTailorCardTypes.contains(card['type']);

/// An answer to a customising step (web `handle_resume_builder_tailor_step`).
enum TailorAction { accept, keep, change, again, pick, pickSkip }

extension TailorActionName on TailorAction {
  String get wire => switch (this) {
    TailorAction.pickSkip => 'pick_skip',
    _ => name,
  };
}

/// The customised resume of one job, section by section (web `tailor_view`).
class TailorView {
  const TailorView(this.raw);

  final Map<String, dynamic> raw;

  String get versionKey => (raw['version_id'] ?? '').toString();
  String get template => readString(raw, 'template');
  bool get isDone => raw['done'] == true;

  /// The section being worked on ("about", "skills", ...).
  String get current => readString(raw, 'current');
  String get targetTitle => readString(raw, 'target_title');
  String get name => readString(raw, 'name');
  String get headline => readString(raw, 'headline');
  String get contact => readString(raw, 'contact');
  String get summary => readString(raw, 'summary');
  List<String> get highlights => _strings(raw['highlights']);
  List<String> get skills => _strings(raw['skills']);
  List<String> get otherSkills => _strings(raw['other_skills']);
  List<String> get education => _strings(raw['education']);
  List<String> get certifications => _strings(raw['certifications']);
  List<String> get languages => _strings(raw['languages']);
  List<String> get volunteeringLines => _strings(raw['volunteering_lines']);
  List<String> get images => _strings(raw['images']);
  List<TailorJob> get experience =>
      readList(raw['experience']).map(TailorJob.fromJson).toList();
  List<TailorJob> get volunteering =>
      readList(raw['volunteering']).map(TailorJob.fromJson).toList();

  /// Whether a section was customised: `tailored: {about: true, ...}`.
  bool isTailored(String section) {
    final tailored = raw['tailored'];
    return tailored is Map && tailored[section] == true;
  }

  /// A finished customised resume is a set of page images.
  bool get isPages => isDone && images.isNotEmpty;

  static TailorView? fromJson(Object? json) =>
      json is Map<String, dynamic> ? TailorView(json) : null;
}

/// One job of the customised experience.
class TailorJob {
  const TailorJob({
    required this.title,
    required this.subline,
    required this.bullets,
    required this.isTailored,
    required this.isCurrent,
  });

  factory TailorJob.fromJson(Map<String, dynamic> json) => TailorJob(
    title: readString(json, 'title'),
    subline: readString(json, 'subline'),
    bullets: _strings(json['bullets']),
    isTailored: json['tailored'] == true,
    isCurrent: json['current'] == true,
  );

  final String title;
  final String subline;
  final List<String> bullets;
  final bool isTailored;
  final bool isCurrent;
}

/// Navi's reply to one customising request: her text, a card, and the
/// customised resume panel when it changed.
class TailorReply {
  const TailorReply({
    required this.message,
    required this.card,
    required this.view,
    required this.isDone,
  });

  factory TailorReply.fromJson(Map<String, dynamic> json) => TailorReply(
    message: readString(json, 'message'),
    card: json['card'] is Map<String, dynamic>
        ? json['card'] as Map<String, dynamic>
        : null,
    view: TailorView.fromJson(json['view']),
    isDone: json['done'] == true,
  );

  final String message;
  final Map<String, dynamic>? card;
  final TailorView? view;
  final bool isDone;
}

/// A saved customised resume (at most two).
class TailoredVersion {
  const TailoredVersion({
    required this.id,
    required this.title,
    required this.created,
    this.fileName = '',
  });

  factory TailoredVersion.fromJson(Map<String, dynamic> json) =>
      TailoredVersion(
        id: (json['id'] ?? '').toString(),
        title: readString(json, 'title'),
        created: readString(json, 'created'),
        fileName: readString(json, 'file_name'),
      );

  final String id;
  final String title;
  final String created;

  /// The name the file is saved under (empty when the backend sends none).
  final String fileName;
}

/// Result of downloading a customised resume: files by format.
class TailorDownload {
  const TailorDownload({
    required this.files,
    required this.view,
    this.format = '',
  });

  factory TailorDownload.fromJson(Map<String, dynamic> json) {
    final files = json['files'];
    return TailorDownload(
      files: files is Map
          ? files.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
      view: TailorView.fromJson(json['view']),
    );
  }

  final Map<String, String> files;
  final TailorView? view;

  /// The format the user asked for (empty from the API; the sheet sets it).
  final String format;

  TailorDownload withFormat(String format) =>
      TailorDownload(files: files, view: view, format: format);

  /// The CDN path of the file in the asked format (PDF when none is named).
  String? get requestedPath => files[format.isEmpty ? 'pdf' : format];
}
