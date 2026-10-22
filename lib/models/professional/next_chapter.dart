import '../../json/common/auth_json.dart';

const String _kFlag = 'your_next_chapter';
const String kJobTypeError = 'Please select at least one job type';
const String kLocationError =
    'Please select at least one work location preference';
const String kRelocateError =
    'Please indicate whether you are willing to relocate';

/// The "Your Next Chapter" answers the profile overlay shows and sends (web:
/// `your_next_chapter` state of the `professional_profile_overlay` modal).
class NextChapter {
  const NextChapter({
    this.jobTypes = const [],
    this.locations = const [],
    this.willingToRelocate = '',
    this.referralCode = '',
  });

  /// Rebuilds the saved answers from `/professional_resume_builder` data
  /// (web: `get_professional_resume_builder`): comma lists become label lists.
  factory NextChapter.fromJson(Map<String, dynamic> json, AuthJson auth) {
    final saved = _split(json['job_type']);
    final mapping = auth.jobTypeMapping;
    final referral = '${json['referral_code'] ?? ''}';
    return NextChapter(
      jobTypes: [
        for (final o in auth.jobTypes)
          if (saved.contains(mapping[o.label])) o.label,
      ],
      locations: _split(json['location_preference']),
      willingToRelocate: '${json['willing_to_relocate'] ?? ''}',
      referralCode: auth.referralCodes.any((o) => o.label == referral)
          ? referral
          : '',
    );
  }

  final List<String> jobTypes;
  final List<String> locations;
  final String willingToRelocate;
  final String referralCode;

  NextChapter copyWith({
    List<String>? jobTypes,
    List<String>? locations,
    String? willingToRelocate,
    String? referralCode,
  }) => NextChapter(
    jobTypes: jobTypes ?? this.jobTypes,
    locations: locations ?? this.locations,
    willingToRelocate: willingToRelocate ?? this.willingToRelocate,
    referralCode: referralCode ?? this.referralCode,
  );

  /// Web `YourNextChapterValidation`: field name to message.
  Map<String, String> validate() => {
    if (jobTypes.isEmpty) 'job_type': kJobTypeError,
    if (locations.isEmpty) 'location_preference': kLocationError,
    if (willingToRelocate.isEmpty) 'willing_to_relocate': kRelocateError,
  };

  /// Body of the web's `handle_professional_your_next_chapter` POST.
  Map<String, dynamic> toBody({
    required String email,
    required Map<String, String> jobTypeMapping,
  }) => {
    'job_type': [for (final t in jobTypes) jobTypeMapping[t]],
    'location_preference': locations.join(','),
    'willing_to_relocate': willingToRelocate,
    'referral_code': referralCode,
    'mode_of_communication': null,
    'flag': _kFlag,
    'email_id': email,
  };
}

/// What the overlay shows: the parsed About text and the saved answers.
class ResumeBuilderData {
  const ResumeBuilderData({required this.about, required this.answers});

  final String about;
  final NextChapter answers;
}

List<String> _split(Object? raw) => [
  for (final part in '${raw ?? ''}'.split(','))
    if (part.trim().isNotEmpty) part.trim(),
];
