import 'package:flutter/foundation.dart';

import '../../json/employer/applicants_json.dart';
import '../../models/employer/applicant.dart';
import '../../models/employer/applicant_filters.dart';
import '../../models/employer/applicant_job.dart';
import '../../models/employer/applicant_list.dart';
import '../../models/employer/applicant_status.dart';
import '../../models/employer/applicants_page.dart';
import '../../models/employer/best_fit_candidate.dart';
import '../../models/employer/status_action.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/applicants_service.dart';
import '../../validate/employer/applicants_validators.dart';

const String kAllCategories = 'All';
const String kDefaultJobStatus = 'Open';

/// The status label the Applicants status filter uses for a job status in
/// any spelling ("opened", "Open", "closed" ...). Blank means Open.
String jobStatusLabel(String status) {
  final lower = status.trim().toLowerCase();
  if (lower.isEmpty || lower.startsWith('open')) return kDefaultJobStatus;
  return '${lower[0].toUpperCase()}${lower.substring(1)}';
}

/// The Applicants tab: the employer's jobs, the applicants of the chosen job
/// with its status and category, filters, name search and sort. Detail,
/// notes and the interview invitation live in `ApplicantDetailStore`.
class ApplicantsStore extends ChangeNotifier {
  ApplicantsStore(this._service) {
    _loadStatics();
  }

  final ApplicantsService _service;
  ApplicantsJson? _statics;
  int _requestId = 0;

  String _jobStatus = kDefaultJobStatus;
  String _category = kAllCategories;
  List<ApplicantJob> _jobs = const [];
  ApplicantJob? _job;
  List<Applicant> _source = const [];
  List<BestFitCandidate> _bestFit = const [];
  ApplicantFilters _filters = const ApplicantFilters();
  String _searchText = '';
  String _sort = kSortAscending;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  final Map<String, StatusAction> _busy = {};

  ApplicantsJson? get statics => _statics;
  String get jobStatus => _jobStatus;
  String get category => _category;
  List<ApplicantJob> get jobs => _jobs;
  ApplicantJob? get job => _job;
  ApplicantFilters get filters => _filters;
  String get searchText => _searchText;
  String get sort => _sort;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  /// Best-fit candidates the dashboard call returned for the chosen job.
  List<BestFitCandidate> get bestFitPrefetch => _bestFit;

  int get totalCount => _source.length;
  List<Applicant> get visible =>
      ApplicantList.sorted(ApplicantList.search(_source, _searchText), _sort);

  /// True while the list is narrowed by a category, filters or search.
  bool get isNarrowed =>
      _category != kAllCategories ||
      !_filters.isEmpty ||
      _searchText.trim().isNotEmpty;

  bool isBusy(String professionalId) => _busy.containsKey(professionalId);

  /// The decision running for one applicant, or null when none is.
  StatusAction? busyAction(String professionalId) => _busy[professionalId];

  Future<void> _loadStatics() async {
    _statics = await ApplicantsJson.load();
    notifyListeners();
  }

  /// Loads the list the first time the tab is shown.
  Future<void> load() async {
    if (_isLoading || _hasLoaded) return;
    await _loadView(jobId: '', category: kAllCategories);
  }

  /// A fresh visit: status, category, filters, search and sort go back to
  /// the defaults and the default job list loads again with the skeleton.
  /// Replies of requests started before are ignored.
  Future<void> resetAndLoad() {
    _jobStatus = kDefaultJobStatus;
    _resetView();
    _refreshError = null;
    return _loadView(jobId: '', category: kAllCategories);
  }

  Future<void> reload() =>
      _loadView(jobId: _job?.id ?? '', category: _category);

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the list stays on screen.
  String? get refreshError => _refreshError;

  /// Pull-to-refresh: re-calls the list endpoint for the chosen job and
  /// category, keeping the filters, search and sort. A loaded list stays on
  /// screen (no skeleton) and survives a failed call; with nothing loaded it
  /// behaves like [reload].
  Future<void> refresh() {
    _refreshError = null;
    if (!_hasLoaded || _error != null) return reload();
    return _loadView(
      jobId: _job?.id ?? '',
      category: _category,
      isSilent: true,
    );
  }

  /// "View applicants" on a job card: shows [status] ("Open", "Closed",
  /// "Paused" or the backend `opened`/`closed`/`paused`) and loads that job,
  /// as the web's `/employer/candidates?job=` does. Replaces any load running.
  Future<void> openJob({required String jobId, required String status}) {
    _jobStatus = jobStatusLabel(status);
    _resetView();
    return _loadView(jobId: jobId, category: kAllCategories);
  }

  Future<void> selectJob(ApplicantJob job) {
    _resetView();
    return _loadView(jobId: job.id, category: kAllCategories);
  }

  /// Applies the status and category chosen in the sheet. A new job status
  /// reloads the jobs and shows the first one, as on the web.
  Future<void> applyStatusAndCategory({
    required String jobStatus,
    required String category,
  }) async {
    final statusChanged = jobStatus != _jobStatus;
    _jobStatus = jobStatus;
    _resetView();
    if (statusChanged || _job == null) {
      return _loadView(jobId: '', category: category);
    }
    if (category == kAllCategories) {
      return _loadView(jobId: _job!.id, category: category);
    }
    return _loadCategory(category);
  }

  Future<void> _loadCategory(String category) async {
    final requestId = ++_requestId;
    _begin();
    try {
      final applicants = await _service.fetchByCategory(
        jobId: _job!.id,
        category: category,
      );
      if (requestId != _requestId) return;
      _category = category;
      _source = _stamp(applicants, category);
      _finish();
    } on ApiException catch (e) {
      if (requestId == _requestId) _fail(e.message);
    }
  }

  Future<void> _loadView({
    required String jobId,
    required String category,
    bool isSilent = false,
  }) async {
    final requestId = ++_requestId;
    if (!isSilent) _begin();
    try {
      final ApplicantsPage page = await _service.fetchApplicants(
        jobStatus: _jobStatus,
        jobId: jobId,
      );
      if (requestId != _requestId) return;
      var applicants = page.applicants;
      final job = page.job;
      if (category != kAllCategories && job != null) {
        applicants = _stamp(
          await _service.fetchByCategory(jobId: job.id, category: category),
          category,
        );
        if (requestId != _requestId) return;
      }
      _jobs = page.jobs;
      _job = job;
      _bestFit = page.bestFit;
      _category = category;
      _source = applicants;
      _finish();
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      if (isSilent) {
        _refreshError = e.message;
        _finish();
      } else {
        _fail(e.message);
      }
    }
  }

  /// A category call does not say each applicant's status; the category does.
  List<Applicant> _stamp(List<Applicant> applicants, String category) {
    final status = ApplicantStatus.parse(category);
    if (status == null) return applicants;
    return [
      for (final a in applicants)
        a.status == null ? a.copyWith(status: status) : a,
    ];
  }

  void _resetView() {
    _category = kAllCategories;
    _filters = const ApplicantFilters();
    _searchText = '';
    _sort = kSortAscending;
  }

  void _begin() {
    _isLoading = true;
    _error = null;
    notifyListeners();
  }

  void _finish() {
    _isLoading = false;
    _hasLoaded = true;
    notifyListeners();
  }

  void _fail(String message) {
    _isLoading = false;
    _hasLoaded = true;
    _error = message;
    notifyListeners();
  }

  /// Narrows the job's applicants to the chosen skills and cities. Returns the
  /// web's toast text when the filters cannot be applied, else null.
  Future<String?> applyFilters(ApplicantFilters filters) async {
    final job = _job;
    final problem = applicantFilterError(
      jobId: job?.id ?? '',
      filters: filters,
    );
    if (problem != null) return problem;
    final requestId = ++_requestId;
    _category = kAllCategories;
    _searchText = '';
    _begin();
    try {
      final applicants = await _service.filter(
        jobId: job!.id,
        filters: filters,
      );
      if (requestId != _requestId) return null;
      _filters = filters;
      _source = applicants;
      _finish();
    } on ApiException catch (e) {
      if (requestId == _requestId) _fail(e.message);
    }
    return null;
  }

  Future<void> clearFilters() {
    _resetView();
    return _loadView(jobId: _job?.id ?? '', category: kAllCategories);
  }

  void search(String text) {
    if (text == _searchText) return;
    _searchText = text;
    notifyListeners();
  }

  void setSort(String value) {
    if (value == _sort) return;
    _sort = value;
    notifyListeners();
  }

  /// Sets [status] for an applicant of the chosen job. Returns an error
  /// message, or null on success. A rejection needs [feedback]. [action] is
  /// the button that asked (it owns the spinner); by default a rejection comes
  /// from Reject and anything else from Shortlist.
  Future<String?> setStatus(
    String professionalId,
    ApplicantStatus status, {
    String feedback = '',
    StatusAction? action,
  }) async {
    final jobId = _job?.id ?? '';
    final errors = validateApplicationStatus(
      jobId: jobId,
      professionalId: professionalId,
      status: status.requestValue,
      feedback: feedback,
    );
    if (errors.isNotEmpty) return firstError(errors);
    _busy[professionalId] =
        action ??
        (status == ApplicantStatus.rejected
            ? StatusAction.reject
            : StatusAction.shortlist);
    notifyListeners();
    try {
      await _service.updateStatus(
        jobId: jobId,
        professionalId: professionalId,
        status: status.requestValue,
        feedback: feedback,
      );
      applyLocalStatus(professionalId, status);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _busy.remove(professionalId);
      notifyListeners();
    }
  }

  /// Mirrors a change made elsewhere (the detail screen) in the list.
  void applyLocalStatus(String professionalId, ApplicantStatus status) {
    _source = [
      for (final a in _source)
        a.professionalId == professionalId ? a.copyWith(status: status) : a,
    ];
    notifyListeners();
  }

  void applyLocalNotes(String professionalId, String notes) {
    _source = [
      for (final a in _source)
        a.professionalId == professionalId ? a.copyWith(notes: notes) : a,
    ];
    notifyListeners();
  }
}
