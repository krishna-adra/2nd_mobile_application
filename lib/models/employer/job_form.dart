const String kPaidLabel = 'Paid';
const String kYesLabel = 'Yes';
const String kOthersLabel = 'Others';
const String kRemoteLabel = 'Remote';
const String kDefaultDuration = '0';

final RegExp _permanentPattern = RegExp('permanent', caseSensitive: false);

/// The values an employer fills in while posting a job (web:
/// `job_post_ui_data`). Single choices are the option label, empty meaning
/// "not chosen". The wizard store mutates one instance and notifies.
class JobForm {
  JobForm();

  /// New posts start like the web's `handle_create_job`: duration 0 and email
  /// notifications on.
  factory JobForm.blank() => JobForm()
    ..durationValue = kDefaultDuration
    ..receiveNotification = kYesLabel;

  /// Id of the saved job or draft this form was loaded from or last saved as.
  String id = '';

  String aboutCompany = '';
  String jobTitle = '';
  String jobOverview = '';
  String workplaceType = '';
  String timeCommitment = '';
  List<String> locations = [];
  String timeZone = '';
  String jobType = '';
  String durationValue = '';
  String durationUnit = '';
  String candidateExperience = '';
  String isPaid = '';
  String currency = '';
  String annualCompensation = '';
  String workSchedule = '';
  List<String> skills = [];
  String specialisation = '';
  String specialisationOthers = '';

  /// Job description as HTML (the web's Quill output).
  String jobDesc = '';
  String requiredResume = '';
  String requiredCoverLetter = '';
  String receiveNotification = '';
  List<String> preScreenQues = [];

  bool get isRemote => workplaceType == kRemoteLabel;
  bool get isPermanent => _permanentPattern.hasMatch(jobType);
  bool get isPaidRole => isPaid == kPaidLabel;

  /// Specialisation as shown to candidates ("Others" is replaced by the text).
  String get specialisationLabel =>
      specialisation == kOthersLabel ? specialisationOthers : specialisation;

  /// A deep copy, so a failed save cannot leave a half-edited original.
  JobForm copy() => JobForm()
    ..id = id
    ..aboutCompany = aboutCompany
    ..jobTitle = jobTitle
    ..jobOverview = jobOverview
    ..workplaceType = workplaceType
    ..timeCommitment = timeCommitment
    ..locations = [...locations]
    ..timeZone = timeZone
    ..jobType = jobType
    ..durationValue = durationValue
    ..durationUnit = durationUnit
    ..candidateExperience = candidateExperience
    ..isPaid = isPaid
    ..currency = currency
    ..annualCompensation = annualCompensation
    ..workSchedule = workSchedule
    ..skills = [...skills]
    ..specialisation = specialisation
    ..specialisationOthers = specialisationOthers
    ..jobDesc = jobDesc
    ..requiredResume = requiredResume
    ..requiredCoverLetter = requiredCoverLetter
    ..receiveNotification = receiveNotification
    ..preScreenQues = [...preScreenQues];
}
