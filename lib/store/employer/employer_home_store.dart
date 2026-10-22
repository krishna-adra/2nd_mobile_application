import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../json/employer/employer_home_json.dart';
import '../../models/employer/home_close_candidate.dart';
import '../../models/employer/home_dashboard.dart';
import '../../models/employer/home_job.dart';
import '../../models/employer/home_job_assignee.dart';
import '../../models/employer/home_job_status.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_home_service.dart';

/// The sort value that keeps the newest post first.
const String kHomeSortDefault = 'default';
const String _kSortAscending = 'asc';
final RegExp _postedDate = RegExp(r'(\d{1,2}) ([A-Za-z]{3}) (\d{4})');
const List<String> _kMonths = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];

/// The employer Home tab (web: `app/(routes)/employer/home/page.js`): the job
/// posts of one status, searched and sorted on the device like the web does,
/// plus the actions on a post. Actions return an error message, or null on
/// success.
class EmployerHomeStore extends ChangeNotifier {
  EmployerHomeStore(this._service, {EmployerHomeJson? json})
    : _json = json; // ignore: prefer_initializing_formals

  final EmployerHomeService _service;
  EmployerHomeJson? _json;

  HomeJobStatus _status = HomeJobStatus.opened;
  String _sort = kHomeSortDefault;
  String _query = '';
  HomeDashboard? _dashboard;
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _requestId = 0;

  HomeJobStatus get status => _status;
  String get sort => _sort;
  String get query => _query;
  HomeDashboard? get dashboard => _dashboard;
  bool get isLoading => _loading;
  bool get isOffline => _offline;
  String? get error => _error;
  EmployerHomeJson? get json => _json;

  /// The posts to show: filtered by the search text, then sorted.
  List<HomeJob> get visibleJobs {
    final needle = _query.trim().toLowerCase();
    final jobs = [
      for (final job in _dashboard?.jobs ?? const <HomeJob>[])
        if (needle.isEmpty || job.title.toLowerCase().contains(needle)) job,
    ];
    if (_sort == kHomeSortDefault) return jobs..sort(_newestFirst);
    return jobs..sort(
      (a, b) => _sort == _kSortAscending ? _byTitle(a, b) : _byTitle(b, a),
    );
  }

  static int _byTitle(HomeJob a, HomeJob b) =>
      a.title.toLowerCase().compareTo(b.title.toLowerCase());

  static int _newestFirst(HomeJob a, HomeJob b) {
    final first = _postedAt(a.postedOn);
    final second = _postedAt(b.postedOn);
    if (first == null || second == null) return 0;
    return second.compareTo(first);
  }

  /// "Tue, 13 Oct 2026" -> a date; null when the text has no date.
  static DateTime? _postedAt(String raw) {
    final match = _postedDate.firstMatch(raw);
    if (match == null) return null;
    final month = _kMonths.indexOf(match.group(2)!.toLowerCase());
    return month < 0
        ? null
        : DateTime(
            int.parse(match.group(3)!),
            month + 1,
            int.parse(match.group(1)!),
          );
  }

  /// Forgets the previous user's data on sign-out. Does not notify: the
  /// screens are being torn down at that moment.
  void reset() {
    _dashboard = null;
    _error = null;
    _offline = false;
    _query = '';
    _sort = kHomeSortDefault;
    _status = HomeJobStatus.opened;
    _requestId++;
  }

  /// Loads the option lists once, then the posts of the current status.
  Future<void> load() async {
    _json ??= await EmployerHomeJson.load();
    await _fetch();
  }

  Future<void> refresh() => _fetch(showSkeleton: false);

  /// A fresh visit: status chip, sort and search go back to the defaults
  /// and the posts load again with the skeleton. Replies of requests
  /// started before are ignored.
  Future<void> resetAndLoad() {
    _status = HomeJobStatus.opened;
    _sort = kHomeSortDefault;
    _query = '';
    _dashboard = null;
    return load();
  }

  Future<void> setStatusFilter(HomeJobStatus next) {
    _status = next;
    return _fetch();
  }

  void setSort(String value) {
    _sort = value;
    notifyListeners();
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  Future<void> _fetch({bool showSkeleton = true}) async {
    final request = ++_requestId;
    _loading = showSkeleton || _dashboard == null;
    _error = null;
    _offline = false;
    notifyListeners();
    try {
      final data = await _service.fetchDashboard(_status);
      if (request != _requestId) return;
      _dashboard = data;
    } on Object catch (e) {
      if (request != _requestId) return;
      if (isNetworkError(e)) {
        _offline = true;
      } else if (e is ApiException) {
        _error = e.message;
      } else {
        rethrow;
      }
    } finally {
      if (request == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void _removeJob(String jobId) {
    final current = _dashboard;
    if (current == null) return;
    _dashboard = current.withJobs([
      for (final job in current.jobs)
        if (job.id != jobId) job,
    ]);
    notifyListeners();
  }

  Future<String?> _run(
    Future<void> Function() action, {
    required VoidCallback onDone,
  }) async {
    try {
      await action();
      onDone();
      return null;
    } on Object catch (e) {
      if (isNetworkError(e)) return kOfflineMessage;
      if (e is ApiException) return e.message;
      rethrow;
    }
  }

  /// Opens or pauses [job]; it then leaves the list of the current status.
  Future<String?> changeStatus(HomeJob job, HomeJobStatus next) => _run(
    () => _service.setStatus(jobId: job.id, status: next),
    onDone: () => _removeJob(job.id),
  );

  /// The applicants of [job], for the "who was hired" question.
  Future<List<HomeCloseCandidate>> closeCandidates(HomeJob job) =>
      _service.fetchCloseCandidates(job.id);

  Future<String?> closeJob(
    HomeJob job, {
    required bool isRoleFilled,
    required List<String> candidateIds,
    required String feedback,
  }) => _run(
    () => _service.closeJob(
      jobId: job.id,
      isRoleFilled: isRoleFilled,
      candidateIds: candidateIds,
      feedback: feedback,
    ),
    onDone: () => _removeJob(job.id),
  );

  Future<String?> deleteJob(HomeJob job) =>
      _run(() => _service.deleteJob(job.id), onDone: () => _removeJob(job.id));

  /// Hands [job] to [assignee]; the card then shows them as its manager.
  Future<String?> assignJob(
    HomeJob job,
    HomeJobAssignee assignee, {
    required bool isConfirmed,
  }) => _run(
    () => _service.assignJob(
      jobId: job.id,
      managerId: job.managerId,
      status: job.status,
      assigneeId: assignee.userId,
      assigneeName: assignee.name,
      isConfirmed: isConfirmed,
    ),
    onDone: () => _replaceJob(
      job.copyWith(assignedUserName: assignee.name, managerId: assignee.userId),
    ),
  );

  void _replaceJob(HomeJob updated) {
    final current = _dashboard;
    if (current == null) return;
    _dashboard = current.withJobs([
      for (final job in current.jobs) job.id == updated.id ? updated : job,
    ]);
    notifyListeners();
  }
}
