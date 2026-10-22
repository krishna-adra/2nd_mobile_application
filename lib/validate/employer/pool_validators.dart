import '../common/validators.dart';

/// Toast the web shows when the search box is submitted empty.
const String kPoolSearchRequired = 'Please enter a search term.';

/// Web `pool_invite_to_apply_validator`: a job and a professional are needed
/// (the feedback text and `invite_from` are always sent).
FormErrors validatePoolInvite({String? jobId, String? professionalId}) => {
  if (jobId == null || jobId.isEmpty) 'job': 'Job ID is required',
  if (professionalId == null || professionalId.isEmpty)
    'professional_id': 'Professional ID is required',
};

/// Web `get_pool_candidate_full_data_validator`.
FormErrors validatePoolCandidate({String? professionalId}) => {
  if (professionalId == null || professionalId.isEmpty)
    'professional_id': 'Professional ID is required',
};

/// Web `pool_filter_validator`, the only rule that can fail from the app: the
/// page number must be at least 1.
FormErrors validatePoolFilterPage(int page) => {
  if (page < 1) 'page_number': 'Page number greater than 1',
};
