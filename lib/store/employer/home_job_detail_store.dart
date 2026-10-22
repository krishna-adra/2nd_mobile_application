import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/employer/home_job.dart';
import '../../models/employer/home_job_detail.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_home_service.dart';

const String _kNotFound = 'This job post could not be found.';

/// One job post for the "Job details" page. The page opens with the card's
/// numbers already known; this loads the rest of the post.
class HomeJobDetailStore extends ChangeNotifier {
  HomeJobDetailStore(this._service);

  final EmployerHomeService _service;

  HomeJobDetail? _detail;
  String? _jobId;
  bool _loading = false;
  bool _offline = false;
  String? _error;

  HomeJobDetail? get detail => _detail;

  /// Id of the job the state belongs to, so a page never shows another job's post.
  String? get jobId => _jobId;
  bool get isLoading => _loading;
  bool get isOffline => _offline;
  String? get error => _error;

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the loaded post stays on screen.
  String? get refreshError => _refreshError;

  /// Pull-to-refresh: refetches the post and swaps it in without clearing
  /// the page. With nothing loaded yet it behaves like [load].
  Future<void> refresh(HomeJob job) async {
    _refreshError = null;
    if (_jobId != job.id || _detail == null) return load(job);
    try {
      _detail = await _service.fetchJob(jobId: job.id) ?? _detail;
    } on Object catch (e) {
      if (isNetworkError(e)) {
        _refreshError = kOfflineMessage;
      } else if (e is ApiException) {
        _refreshError = e.message;
      } else {
        rethrow;
      }
    }
    notifyListeners();
  }

  Future<void> load(HomeJob job) async {
    _jobId = job.id;
    _detail = null;
    _loading = true;
    _error = null;
    _offline = false;
    notifyListeners();
    try {
      _detail = await _service.fetchJob(jobId: job.id);
      if (_detail == null) _error = _kNotFound;
    } on Object catch (e) {
      if (isNetworkError(e)) {
        _offline = true;
      } else if (e is ApiException) {
        _error = e.message;
      } else {
        rethrow;
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
