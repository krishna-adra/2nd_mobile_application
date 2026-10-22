import '../../models/employer/job_form.dart';
import '../../models/employer/job_modes.dart';
import '../common/validators.dart';

/// Ports of the web app's `validate/employer_create_job.js`, with its
/// messages. Error keys are the web's field names.

const int kOverviewMaxLength = 600;
const int kAboutCompanyMaxLength = 2000;
const int kJobTitleMaxLength = 76;
const int kMaxPreScreenQuestions = 3;
const int _kOverviewHardMax = 900;
const int _kOverviewMin = 30;
const int _kDescMin = 250;
const int _kDescMax = 10000;

final RegExp _emptyQuillLine = RegExp(r'<p><br></p>', caseSensitive: false);
final RegExp _tag = RegExp(r'<[^>]*>');
final RegExp _numericEntity = RegExp(r'&#(\d+);');
const Map<String, String> _entities = {
  '&nbsp;': ' ',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&amp;': '&',
};

/// Visible character count of rich-text [html] (web: `getPlainTextLength`):
/// empty editor lines are dropped, tags removed and entities decoded.
int plainTextLength(String html) {
  var text = html.replaceAll(_emptyQuillLine, '').replaceAll(_tag, '');
  _entities.forEach((entity, value) => text = text.replaceAll(entity, value));
  text = text.replaceAllMapped(
    _numericEntity,
    (m) => String.fromCharCode(int.parse(m.group(1)!)),
  );
  return text.length;
}

bool _blank(String value) => value.isEmpty;

FormErrors _basics(JobForm f) {
  final errors = <String, String>{};
  if (_blank(f.jobTitle)) errors['job_title'] = 'Job role is required';
  if (_blank(f.jobOverview)) {
    errors['job_overview'] = 'Job overview is required';
  } else {
    if (f.jobOverview.length > _kOverviewHardMax) {
      errors['job_overview'] = 'Job overview must be less than 900 characters';
    }
    if (f.jobOverview.length < _kOverviewMin) {
      errors['job_overview'] = 'Job overview must be at least 30 characters';
    }
  }
  if (_blank(f.workplaceType)) {
    errors['workplace_type'] = 'Workplace type is required';
  }
  if (_blank(f.timeCommitment)) {
    errors['time_commitment'] = 'Time commitment is required';
  }
  if (f.locations.isEmpty && !f.isRemote) {
    errors['location'] = 'Location is required';
  }
  if (_blank(f.timeZone)) errors['time_zone'] = 'Time zone is required';
  if (_blank(f.jobType)) errors['job_type'] = 'Job type is required';
  if (!f.isPermanent) {
    final value = int.tryParse(f.durationValue) ?? 0;
    if (_blank(f.durationValue) || value == 0) {
      errors['duration_value'] = 'Duration is required';
    }
    if (_blank(f.durationUnit)) errors['duration'] = 'Duration is required';
  }
  if (f.isPaidRole) {
    if (_blank(f.currency)) {
      errors['annual_compensation'] = 'Currency is required';
    }
    if (_blank(f.annualCompensation)) {
      errors['annual_compensation'] = 'Annual compensation is required';
    }
  }
  if (_blank(f.isPaid)) errors['is_paid'] = 'Compensation is required';
  return errors;
}

FormErrors _skills(JobForm f) {
  final errors = <String, String>{};
  if (f.skills.isEmpty) errors['skills'] = 'Skills are required';
  if (_blank(f.specialisation)) {
    errors['specialisation'] = 'Functional Specialization is required';
  } else if (f.specialisation == kOthersLabel &&
      _blank(f.specialisationOthers.trim())) {
    errors['specialisation'] = 'Please specify the functional specialization';
  }
  final length = plainTextLength(f.jobDesc);
  if (length == 0) {
    errors['job_desc'] = 'Job description is required';
  } else {
    if (length > _kDescMax) {
      errors['job_desc'] =
          'Job description must be less than 10,000 characters';
    }
    if (length < _kDescMin) {
      errors['job_desc'] = 'Job description must be at least 250 characters';
    }
  }
  return errors;
}

FormErrors _questions(JobForm f) => {
  if (_blank(f.requiredResume)) 'required_resume': 'Resume is required',
  if (_blank(f.requiredCoverLetter))
    'required_cover_letter': 'Cover letter is required',
  if (_blank(f.receiveNotification))
    'receive_notification': 'Receive notification is required',
};

/// Errors of one wizard page; the review page checks every field.
FormErrors validateCreateJob(JobForm form, PostStage stage) => switch (stage) {
  PostStage.how => const {},
  PostStage.basics => _basics(form),
  PostStage.skills => _skills(form),
  PostStage.questions => _questions(form),
  PostStage.review => {..._basics(form), ..._skills(form), ..._questions(form)},
};

/// The page that shows the error of [key], so the review page can send the
/// employer to the first page that needs fixing.
PostStage stageOfError(String key) => switch (key) {
  'skills' || 'specialisation' || 'job_desc' => PostStage.skills,
  'required_resume' ||
  'required_cover_letter' ||
  'receive_notification' => PostStage.questions,
  _ => PostStage.basics,
};

/// Number of fields to fix; the two halves of the duration count once, as
/// they share one message on screen.
int errorFieldCount(FormErrors errors) =>
    errors.length -
    (errors.containsKey('duration') && errors.containsKey('duration_value')
        ? 1
        : 0);
