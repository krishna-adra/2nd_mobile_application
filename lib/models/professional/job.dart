import 'job_question.dart';

/// Profile completeness needed to apply for a sponsored job (web: `>= 60`).
const int kApplyMinProfilePercent = 60;

/// Recommendations are only fetched above this completeness (web: `> 60`).
const int kRecommendationsMinProfilePercent = 60;

const String _aiRecommendation = 'AI Recommendation';
const String _yes = 'Y';
const String _statusOpened = 'opened';
const String _statusPaused = 'paused';
const String _statusClosed = 'closed';
const String _saved = 'saved';
const String _applied = 'applied';
const String _notInterested = 'not_interested';
const String _awaitingFeedback = 'N';

String _str(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value == null || value == 'nan' ? '' : value.toString().trim();
}

/// A job as returned by the list and detail endpoints. A job with a
/// `pricing_category` is a 2nd Careers sponsored job; the rest are listings
/// from elsewhere that can only be applied for on their own site.
class Job {
  const Job({
    required this.id,
    this.feedbackJobId = 0,
    this.jobReferenceId = '',
    this.title = '',
    this.companyName = '',
    this.profileImage = '',
    this.createdAt = '',
    this.overview = '',
    this.description = '',
    this.workplaceType = '',
    this.workSchedule = '',
    this.jobType = '',
    this.isPaid = false,
    this.pricingCategory = '',
    this.savedStatus = '',
    this.appliedStatus = '',
    this.applicationStatus = '',
    this.appliedOn = '',
    this.jobStatus = '',
    this.invitedByEmployer = '',
    this.invitedMessage = '',
    this.employerFeedback = '',
    this.recommendedBy = '',
    this.recommendedNotes = '',
    this.feedbackCollected = '',
    this.notInterestedStatus = '',
    this.applyLink = '',
    this.locations = const [],
    this.city = '',
    this.state = '',
    this.country = '',
    this.sector = '',
    this.specialisation = '',
    this.skills = '',
    this.timeCommitment = '',
    this.timezone = '',
    this.duration = '',
    this.employerType = '',
    this.companyDescription = '',
    this.annualCompensation = '',
    this.currency = '',
    this.candidateExperience = '',
    this.requiredResume = false,
    this.requiredCoverLetter = false,
    this.userResume = '',
    this.questions = const [],
    this.profilePercentage,
    this.seniority = '',
    this.functionalSpecification = '',
    this.functionalSpecificationOthers = '',
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    final places = (json['location'] ?? json['locations']) as List? ?? const [];
    return Job(
      id: (json['id'] as num?)?.toInt() ?? 0,
      feedbackJobId:
          (json['job_id'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      jobReferenceId: _str(json, 'job_reference_id'),
      title: _str(json, 'job_title'),
      companyName: _str(json, 'company_name'),
      profileImage: _str(json, 'profile_image'),
      createdAt: _str(json, 'created_at'),
      overview: _str(json, 'job_overview'),
      description: _str(json, 'job_desc'),
      workplaceType: _str(json, 'workplace_type'),
      workSchedule: _str(json, 'work_schedule'),
      jobType: _str(json, 'job_type'),
      isPaid: _str(json, 'is_paid') == _yes,
      pricingCategory: _str(json, 'pricing_category'),
      savedStatus: _str(json, 'saved_status'),
      appliedStatus: _str(json, 'applied_status'),
      applicationStatus: _str(json, 'application_status'),
      appliedOn: _str(json, 'applied_on'),
      jobStatus: _str(json, 'job_status').toLowerCase(),
      invitedByEmployer: _str(json, 'invited_by_employer'),
      invitedMessage: _str(json, 'invited_message'),
      employerFeedback: _str(json, 'feedback'),
      recommendedBy: _str(json, 'recommended_by'),
      recommendedNotes: _str(json, 'sc_recommended_notes'),
      feedbackCollected: _str(json, 'feedback_collected'),
      notInterestedStatus: _str(json, 'not_interested_status'),
      applyLink: _str(json, 'apply_link'),
      locations: [
        for (final place in places.whereType<Map<String, dynamic>>())
          [
            _str(place, 'city'),
            _str(place, 'country'),
          ].where((p) => p.isNotEmpty).join(', '),
      ],
      city: _str(json, 'city').isEmpty
          ? _str(json, 'job_city')
          : _str(json, 'city'),
      state: _str(json, 'state').isEmpty
          ? _str(json, 'job_state')
          : _str(json, 'state'),
      country: _str(json, 'country'),
      sector: _str(json, 'sector'),
      specialisation: _str(json, 'specialisation'),
      skills: _str(json, 'skills'),
      timeCommitment: _str(json, 'time_commitment'),
      timezone: _str(json, 'timezone'),
      duration: _str(json, 'duration'),
      employerType: _str(json, 'employer_type'),
      companyDescription: _str(json, 'company_description'),
      annualCompensation: _str(json, 'annual_compensation'),
      currency: _str(json, 'currency'),
      candidateExperience: _str(json, 'candidate_experience').isEmpty
          ? _str(json, 'candidate_Experience')
          : _str(json, 'candidate_experience'),
      requiredResume: _str(json, 'required_resume') == _yes,
      requiredCoverLetter: _str(json, 'required_cover_letter') == _yes,
      userResume: _str(json, 'user_resume'),
      seniority: _str(json, 'seniority'),
      functionalSpecification: _str(json, 'functional_specification'),
      functionalSpecificationOthers: _str(
        json,
        'functional_specification_others',
      ),
      questions: [
        for (final q
            in (json['questions'] as List? ?? const [])
                .whereType<Map<String, dynamic>>())
          JobQuestion.fromJson(q),
      ],
      profilePercentage: (json['profile_percentage'] as num?)?.toInt(),
    );
  }

  final int id;

  /// Id the feedback endpoint expects (`job_id`, falling back to [id]).
  final int feedbackJobId;

  /// `job_reference_id`; the share link is asked for with it, else with [id].
  final String jobReferenceId;
  final String title;
  final String companyName;

  /// Company logo: CDN path or address (`profile_image`); empty when the company has none.
  final String profileImage;
  final String createdAt;
  final String overview;

  /// HTML from the employer's editor.
  final String description;
  final String workplaceType;
  final String workSchedule;
  final String jobType;
  final bool isPaid;
  final String pricingCategory;
  final String savedStatus;
  final String appliedStatus;
  final String applicationStatus;
  final String appliedOn;
  final String jobStatus;
  final String invitedByEmployer;
  final String invitedMessage;
  final String employerFeedback;
  final String recommendedBy;
  final String recommendedNotes;
  final String feedbackCollected;
  final String notInterestedStatus;
  final String applyLink;

  /// "City, Country" labels.
  final List<String> locations;
  final String city;
  final String state;
  final String country;
  final String sector;
  final String specialisation;
  final String skills;
  final String timeCommitment;
  final String timezone;
  final String duration;
  final String employerType;
  final String companyDescription;
  final String annualCompensation;
  final String currency;
  final String candidateExperience;
  final bool requiredResume;

  /// External (scraped) jobs only; "nan" values from the feed are hidden.
  final String seniority;
  final String functionalSpecification;
  final String functionalSpecificationOthers;
  final bool requiredCoverLetter;
  final String userResume;
  final List<JobQuestion> questions;

  /// The signed-in user's profile completeness, echoed by the job endpoints.
  final int? profilePercentage;

  /// What `/admin_get_public_job_link` takes as `job_id` (web: `job_reference_id || id`).
  Object get shareJobId => jobReferenceId.isEmpty
      ? id
      : (int.tryParse(jobReferenceId) ?? jobReferenceId);

  bool get isSponsored => pricingCategory.isNotEmpty;
  bool get isSaved => savedStatus == _saved;
  bool get isApplied => appliedStatus == _applied;
  bool get isNotInterested => notInterestedStatus == _notInterested;
  bool get isPaused => jobStatus == _statusPaused;
  bool get isClosed => jobStatus == _statusClosed;
  bool get isOpen => jobStatus.isEmpty || jobStatus == _statusOpened;
  bool get isInvited => invitedByEmployer == '1$_yes';
  bool get isRecommended => recommendedBy.isNotEmpty;
  bool get isAiRecommended => recommendedBy == _aiRecommendation;
  bool get needsFeedbackFirst => feedbackCollected == _awaitingFeedback;
  bool get hasApplyRequirements =>
      requiredResume || requiredCoverLetter || questions.isNotEmpty;

  /// Where the job is: first location for sponsored jobs, city for others.
  String get place => locations.isNotEmpty ? locations.first : city;

  /// Two-letter tile text taken from the company name.
  String get initials {
    final words = companyName
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '2C';
    final letters = words.length == 1
        ? words.first.substring(0, words.first.length.clamp(1, 2))
        : '${words[0][0]}${words[1][0]}';
    return letters.toUpperCase();
  }

  Job copyWith({
    String? savedStatus,
    String? appliedStatus,
    String? notInterestedStatus,
    String? feedbackCollected,
    String? recommendedBy,
    String? recommendedNotes,
  }) {
    return Job(
      id: id,
      feedbackJobId: feedbackJobId,
      jobReferenceId: jobReferenceId,
      title: title,
      companyName: companyName,
      profileImage: profileImage,
      createdAt: createdAt,
      overview: overview,
      description: description,
      workplaceType: workplaceType,
      workSchedule: workSchedule,
      jobType: jobType,
      isPaid: isPaid,
      pricingCategory: pricingCategory,
      savedStatus: savedStatus ?? this.savedStatus,
      appliedStatus: appliedStatus ?? this.appliedStatus,
      applicationStatus: applicationStatus,
      appliedOn: appliedOn,
      jobStatus: jobStatus,
      invitedByEmployer: invitedByEmployer,
      invitedMessage: invitedMessage,
      employerFeedback: employerFeedback,
      recommendedBy: recommendedBy ?? this.recommendedBy,
      recommendedNotes: recommendedNotes ?? this.recommendedNotes,
      feedbackCollected: feedbackCollected ?? this.feedbackCollected,
      notInterestedStatus: notInterestedStatus ?? this.notInterestedStatus,
      applyLink: applyLink,
      locations: locations,
      city: city,
      state: state,
      country: country,
      sector: sector,
      specialisation: specialisation,
      skills: skills,
      timeCommitment: timeCommitment,
      timezone: timezone,
      duration: duration,
      employerType: employerType,
      companyDescription: companyDescription,
      annualCompensation: annualCompensation,
      currency: currency,
      candidateExperience: candidateExperience,
      requiredResume: requiredResume,
      requiredCoverLetter: requiredCoverLetter,
      userResume: userResume,
      questions: questions,
      profilePercentage: profilePercentage,
      seniority: seniority,
      functionalSpecification: functionalSpecification,
      functionalSpecificationOthers: functionalSpecificationOthers,
    );
  }
}
