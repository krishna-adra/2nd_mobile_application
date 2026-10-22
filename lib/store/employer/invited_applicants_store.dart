import 'package:flutter/foundation.dart';

import '../../models/employer/invited_applicant.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/applicant_outreach_service.dart';

/// The "Invited applicants" page: professionals the employer invited to apply
/// for one job, narrowed by how they were invited and by a search.
class InvitedApplicantsStore extends ChangeNotifier {
  InvitedApplicantsStore(this._service);

  final ApplicantOutreachService _service;
  int _requestId = 0;

  String _jobId = '';
  String _jobTitle = '';
  List<InvitedApplicant> _items = const [];
  String _mode = '';
  String _searchText = '';
  bool _isLoading = false;
  String? _error;

  String get jobTitle => _jobTitle;
  String get mode => _mode;
  String get searchText => _searchText;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// The invited professionals matching the chosen invitation source.
  List<InvitedApplicant> get visible => _mode.isEmpty
      ? _items
      : _items.where((i) => i.invitedMode == _mode).toList();

  /// Loads the list for [jobId]; [jobTitle] shows until the backend answers.
  Future<void> load({required String jobId, String jobTitle = ''}) async {
    _jobId = jobId;
    _jobTitle = jobTitle;
    _mode = '';
    _searchText = '';
    await _fetch(() => _service.fetchInvited(jobId));
  }

  String? _refreshError;
  bool _hasLoaded = false;

  /// Why the last [refresh] failed, or null; the list stays on screen.
  String? get refreshError => _refreshError;

  /// Pull-to-refresh: re-calls the list endpoint for the open job, keeping
  /// the invitation filter and search. A loaded list stays on screen (no
  /// skeleton) and survives a failed call.
  Future<void> refresh() {
    _refreshError = null;
    final text = _searchText;
    return _fetch(
      () => text.isEmpty
          ? _service.fetchInvited(_jobId)
          : _service.searchInvited(jobId: _jobId, text: text),
      isSilent: _hasLoaded && _error == null,
    );
  }

  Future<void> _fetch(
    Future<OutreachPage<InvitedApplicant>> Function() call, {
    bool isSilent = false,
  }) async {
    final requestId = ++_requestId;
    if (!isSilent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final page = await call();
      if (requestId != _requestId) return;
      _items = page.items;
      _hasLoaded = true;
      if (page.jobTitle.isNotEmpty) _jobTitle = page.jobTitle;
    } on ApiException catch (e) {
      if (requestId == _requestId) {
        if (isSilent) {
          _refreshError = e.message;
        } else {
          _error = e.message;
        }
      }
    }
    if (requestId != _requestId) return;
    _isLoading = false;
    notifyListeners();
  }

  void setMode(String mode) {
    _mode = mode;
    notifyListeners();
  }

  /// Searches by id, skill, experience or education on the server; an empty
  /// text shows the whole list again.
  Future<void> search(String text) {
    _searchText = text.trim();
    if (_searchText.isEmpty) return _fetch(() => _service.fetchInvited(_jobId));
    return _fetch(
      () => _service.searchInvited(jobId: _jobId, text: _searchText),
    );
  }
}
