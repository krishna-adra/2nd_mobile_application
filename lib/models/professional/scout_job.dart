const String _kSourceSecondCareers = '2nd Careers Job';
const String _kSavedStatus = 'saved';
const String _kSourceRecruiter = 'Via recruiter';
const String matchTagBest = 'Best match';
const String matchTagGood = 'Good match';
const String matchTagClose = 'Close match';
const String thumbUpValue = 'up';
const String thumbDownValue = 'down';
const String resultTypeBest = 'best';
const String resultTypeOther = 'other';
const int _kPercentMax = 100;

/// One job returned by Job Scout (web: `career_copilots_jobs` card fields).
class ScoutJob {
  const ScoutJob({
    required this.id,
    required this.title,
    this.companyName = '',
    this.description = '',
    this.location = '',
    this.employmentType = '',
    this.workMode = '',
    this.applyLink = '',
    this.source = '',
    this.resultType = '',
    this.isSaved = false,
    this.matchPercent,
    this.thumb = '',
    this.thumbReasons = const [],
    this.matchTag = '',
    this.similarReason = '',
    this.raw = const {},
  });

  factory ScoutJob.fromJson(Map<String, dynamic> json) {
    final feedback = json['feedback'];
    return ScoutJob(
      id: json['id'] ?? '',
      title: (json['job_title'] ?? '').toString(),
      companyName: (json['company_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      employmentType: (json['employment_type'] ?? '').toString(),
      workMode: (json['work_mode'] ?? '').toString(),
      applyLink: (json['official_apply_link'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      resultType: (json['result_type'] ?? '').toString(),
      isSaved: json['saved_status'] == _kSavedStatus,
      matchPercent: _percent(json['match_percentage'] ?? json['match_score']),
      thumb: feedback is Map ? (feedback['thumb_type'] ?? '').toString() : '',
      thumbReasons: feedback is Map
          ? List<String>.from((feedback['reasons'] as List?) ?? const [])
          : const [],
      matchTag: (json['match_tag'] ?? '').toString().trim(),
      similarReason: (json['similar_reason'] ?? '').toString().trim(),
      raw: json,
    );
  }

  /// Accepts 0-100 or a 0-1 ratio; null when the backend sends nothing.
  static int? _percent(Object? raw) {
    if (raw is! num) return null;
    final value = raw <= 1 ? raw * _kPercentMax : raw;
    return value.round().clamp(0, _kPercentMax);
  }

  /// Backend id (int or string), sent back unchanged in save/feedback calls.
  final Object id;
  final String title;
  final String companyName;
  final String description;
  final String location;
  final String employmentType;
  final String workMode;

  /// External URL, or the 2nd Careers job id for [isSecondCareers] jobs.
  final String applyLink;
  final String source;
  final String resultType;
  final bool isSaved;
  final int? matchPercent;
  final String thumb;
  final List<String> thumbReasons;

  /// Job Scout v2 tag: "Best match", "Good match", "Close match" or empty.
  final String matchTag;

  /// Why a job that is not a best match was still listed.
  final String similarReason;

  /// The job exactly as the backend sent it; the Excel export writes every field.
  final Map<String, dynamic> raw;

  bool get isSecondCareers => source == _kSourceSecondCareers;
  bool get isViaRecruiter => source == _kSourceRecruiter;
  bool get isCloseMatch => matchTag == matchTagClose;

  /// Only "Best match" shows its own badge; every other job shows
  /// [similarReason] when there is one (web: `career_copilots_jobs` card).
  String get matchBadge => matchTag == matchTagBest ? matchTag : '';

  /// The "not an exact match" badge text, empty for best matches.
  String get reasonBadge => matchTag != matchTagBest ? similarReason : '';

  /// "Company · Location" line under the title.
  String get subtitle =>
      [companyName, location].where((e) => e.isNotEmpty).join(' · ');

  ScoutJob copyWith({
    bool? isSaved,
    String? thumb,
    List<String>? thumbReasons,
  }) => ScoutJob(
    id: id,
    title: title,
    companyName: companyName,
    description: description,
    location: location,
    employmentType: employmentType,
    workMode: workMode,
    applyLink: applyLink,
    source: source,
    resultType: resultType,
    isSaved: isSaved ?? this.isSaved,
    matchPercent: matchPercent,
    thumb: thumb ?? this.thumb,
    thumbReasons: thumbReasons ?? this.thumbReasons,
    matchTag: matchTag,
    similarReason: similarReason,
    raw: raw,
  );

  static List<ScoutJob> listFrom(Object? raw) => raw is List
      ? raw.whereType<Map<String, dynamic>>().map(ScoutJob.fromJson).toList()
      : const [];
}
