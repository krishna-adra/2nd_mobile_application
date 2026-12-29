// What `/resume_agent/apply/check` says about applying to a job (web:
// `handle_resume_builder_apply_check`). Every field is optional on the wire.

const String kMatchGood = 'good';
const String kMatchPartial = 'partial';
const String kMatchNone = 'none';

/// Tag text for each match level (web: `MATCH_TAGS` in `TailorApplyJobCard`).
const Map<String, String> kMatchTagText = {
  kMatchGood: 'Good match',
  kMatchPartial: 'Partial match',
  kMatchNone: 'Not a close match',
};

String _str(Object? v) => (v ?? '').toString();

List<String> _strings(Object? v) => v is List
    ? [for (final e in v) _str(e)].where((e) => e.isNotEmpty).toList()
    : const [];

Map<String, dynamic> _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : const {};

/// A customised resume made for a job.
class ApplyTailoredResume {
  const ApplyTailoredResume({
    required this.id,
    required this.title,
    this.created = '',
    this.fileName = '',
    this.ready = true,
    this.notReadyReason = '',
  });

  factory ApplyTailoredResume.fromJson(Map<String, dynamic> json) =>
      ApplyTailoredResume(
        id: _str(json['id']),
        title: _str(json['title']),
        created: _str(json['created']),
        fileName: _str(json['file_name']),
        ready: json['ready'] != false,
        notReadyReason: _str(json['not_ready_reason']),
      );

  final String id;
  final String title;
  final String created;
  final String fileName;

  /// False when too little was filled in to apply with it.
  final bool ready;
  final String notReadyReason;

  /// The row's main line: the file name, else "Customised for (job title)".
  String get label => fileName.isNotEmpty ? fileName : 'Customised for $title';
}

/// The "2C Resume" Navi made from the profile.
class ApplyGeneratedResume {
  const ApplyGeneratedResume({required this.name, this.created = ''});

  final String name;
  final String created;
}

/// One job requirement and whether the profile meets it.
class ApplyRequirement {
  const ApplyRequirement({
    required this.text,
    required this.status,
    this.evidence = '',
  });

  final String text;

  /// `met`, `partly` or `missing`.
  final String status;
  final String evidence;
}

/// How well the profile matches the job (the `field_check` of a preview).
class ApplyFieldCheck {
  const ApplyFieldCheck({
    this.message = '',
    this.match = '',
    this.blocked = false,
    this.requirements = const [],
    this.missingSkills = const [],
    this.missingExperience = const [],
  });

  factory ApplyFieldCheck.fromJson(Map<String, dynamic> json) =>
      ApplyFieldCheck(
        message: _str(json['message']),
        match: _str(json['match']),
        blocked: json['blocked'] == true,
        requirements: [
          for (final r in (json['requirements'] as List? ?? const []))
            if (r is Map)
              ApplyRequirement(
                text: _str(r['text']),
                status: _str(r['status']),
                evidence: _str(r['evidence']),
              ),
        ],
        missingSkills: _strings(json['missing_skills']),
        missingExperience: _strings(json['missing_experience']),
      );

  final String message;
  final String match;

  /// Older backend flag; a mismatch is advice only now.
  final bool blocked;
  final List<ApplyRequirement> requirements;
  final List<String> missingSkills;
  final List<String> missingExperience;

  /// Match level: "full" (older backend) is "good"; anything missing is "none".
  String get level {
    if (match == 'full') return kMatchGood;
    return match.isEmpty ? kMatchNone : match;
  }

  bool get isNotClose => level == kMatchNone;

  /// Tag text; an unknown level reads as a partial match.
  String get tagText => kMatchTagText[level] ?? kMatchTagText[kMatchPartial]!;

  /// Older backend (no breakdown): the missing items as small tags.
  List<String> get missing => [...missingSkills, ...missingExperience];

  List<ApplyRequirement> withStatus(String status) => [
    for (final r in requirements)
      if (r.status == status) r,
  ];
}

/// The sample "About" / "Relevant Experience" text of a preview.
class ApplySample {
  const ApplySample({this.about = '', this.relevant = const []});

  factory ApplySample.fromJson(Map<String, dynamic> json) => ApplySample(
    about: _str(json['about']),
    relevant: _strings(json['relevant']),
  );

  final String about;
  final List<String> relevant;

  bool get hasContent => about.isNotEmpty || relevant.isNotEmpty;
}

class ApplyCheck {
  const ApplyCheck({
    this.ready = true,
    this.missing = const [],
    this.tailored = const [],
    this.max,
    this.generated,
    this.originalReady = true,
    this.originalNotReadyReason = '',
    this.selectedTailoredId,
    this.jobOpen = true,
    this.alreadyApplied = false,
    this.sample,
    this.fieldCheck,
  });

  factory ApplyCheck.fromJson(Map<String, dynamic> json) {
    final generated = json['generated'];
    final sample = json['sample'];
    final field = json['field_check'];
    final selected = _str(json['selected_tailored_id']);
    return ApplyCheck(
      ready: json['ready'] != false,
      missing: _strings(json['missing']),
      tailored: [
        for (final t in (json['tailored'] as List? ?? const []))
          if (t is Map) ApplyTailoredResume.fromJson(_map(t)),
      ],
      max: (json['max'] as num?)?.toInt(),
      generated: generated is Map && _str(generated['name']).isNotEmpty
          ? ApplyGeneratedResume(
              name: _str(generated['name']),
              created: _str(generated['created']),
            )
          : null,
      originalReady: json['original_ready'] != false,
      originalNotReadyReason: _str(json['original_not_ready_reason']),
      selectedTailoredId: selected.isEmpty ? null : selected,
      jobOpen: json['job_open'] != false,
      alreadyApplied: json['already_applied'] == true,
      sample: sample is Map ? ApplySample.fromJson(_map(sample)) : null,
      fieldCheck: field is Map ? ApplyFieldCheck.fromJson(_map(field)) : null,
    );
  }

  final bool ready;
  final List<String> missing;
  final List<ApplyTailoredResume> tailored;
  final int? max;
  final ApplyGeneratedResume? generated;

  /// False when too little could be read from the user's own resume to apply with.
  final bool originalReady;
  final String originalNotReadyReason;
  final String? selectedTailoredId;
  final bool jobOpen;
  final bool alreadyApplied;
  final ApplySample? sample;
  final ApplyFieldCheck? fieldCheck;
}

/// Which resume an application is sent with.
enum ApplyResumeKind { customised, generated, original, newUpload, none }

/// The tracking label of [kind] (web: the `resume` / `resume_type` values).
String applyResumeLabel(ApplyResumeKind kind) => switch (kind) {
  ApplyResumeKind.customised => 'customised',
  ApplyResumeKind.generated => '2c_resume',
  ApplyResumeKind.original => 'original',
  ApplyResumeKind.newUpload => 'new_upload',
  ApplyResumeKind.none => 'none',
};

/// The resume choice made in the apply sheet.
class ApplyResumeChoice {
  const ApplyResumeChoice({
    this.useExisting = false,
    this.tailoredId,
    this.useGenerated = false,
    this.hasNewFile = false,
  });

  /// An existing resume (original, customised or generated) rather than an upload.
  final bool useExisting;
  final String? tailoredId;
  final bool useGenerated;
  final bool hasNewFile;

  ApplyResumeKind get kind {
    if (useExisting) {
      if (tailoredId != null) return ApplyResumeKind.customised;
      return useGenerated
          ? ApplyResumeKind.generated
          : ApplyResumeKind.original;
    }
    return hasNewFile ? ApplyResumeKind.newUpload : ApplyResumeKind.none;
  }

  /// A customised or 2C resume is made ready at the moment of applying.
  bool get needsPreparing =>
      useExisting && (tailoredId != null || useGenerated);
}
