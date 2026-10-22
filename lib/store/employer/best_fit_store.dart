import 'package:flutter/foundation.dart';

import '../../models/employer/best_fit_candidate.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/applicant_outreach_service.dart';
import '../../validate/employer/applicants_validators.dart';

/// The "Best fit candidates" page: the AI's recommended professionals for one
/// job, with strong-match and not-a-match feedback and the invitation to apply.
class BestFitStore extends ChangeNotifier {
  BestFitStore(this._service);

  final ApplicantOutreachService _service;
  int _requestId = 0;

  String _jobId = '';
  String _jobTitle = '';
  List<BestFitCandidate> _all = const [];
  List<BestFitCandidate> _items = const [];
  String _searchText = '';
  bool _isLoading = false;
  String? _error;

  String get jobId => _jobId;
  String get jobTitle => _jobTitle;
  String get searchText => _searchText;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasAny => _all.isNotEmpty;

  /// The candidates, with those marked "not a match" last.
  List<BestFitCandidate> get visible => [
    ..._items.where((c) => !c.isGreyedOut),
    ..._items.where((c) => c.isGreyedOut),
  ];

  /// Shows [prefetched] candidates at once (the dashboard returned them) and
  /// falls back to the backend when there are none.
  Future<void> load({
    required String jobId,
    String jobTitle = '',
    List<BestFitCandidate> prefetched = const [],
  }) async {
    final requestId = ++_requestId;
    _jobId = jobId;
    _jobTitle = jobTitle;
    _searchText = '';
    _error = null;
    if (prefetched.isNotEmpty) {
      _all = prefetched;
      _items = prefetched;
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final page = await _service.fetchBestFit(jobId);
      if (requestId != _requestId) return;
      _all = page.items;
      _items = page.items;
      if (page.jobTitle.isNotEmpty) _jobTitle = page.jobTitle;
    } on ApiException catch (e) {
      if (requestId == _requestId) _error = e.message;
    }
    if (requestId != _requestId) return;
    _isLoading = false;
    notifyListeners();
  }

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the candidates stay on screen.
  String? get refreshError => _refreshError;

  /// Pull-to-refresh: always calls the backend (the dashboard's prefetched
  /// list may be old), keeping the search text. The candidates stay on
  /// screen, and survive a failed call; after an error it shows the skeleton.
  Future<void> refresh() async {
    _refreshError = null;
    if (_jobId.isEmpty) return;
    final requestId = ++_requestId;
    final isSilent = _error == null;
    if (!isSilent) {
      _error = null;
      _isLoading = true;
      notifyListeners();
    }
    try {
      final page = await _service.fetchBestFit(_jobId);
      if (requestId != _requestId) return;
      _all = page.items;
      _items = _searchText.isEmpty
          ? page.items
          : (await _service.searchBestFit(jobId: _jobId, text: _searchText))
                .items;
      if (page.jobTitle.isNotEmpty) _jobTitle = page.jobTitle;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      if (isSilent) {
        _refreshError = e.message;
      } else {
        _error = e.message;
      }
    }
    if (requestId != _requestId) return;
    _isLoading = false;
    notifyListeners();
  }

  /// Searches by user id, skill, experience or education on the server, as the
  /// web does; an empty text shows the whole list again.
  Future<void> search(String text) async {
    final requestId = ++_requestId;
    _searchText = text.trim();
    _error = null;
    if (_searchText.isEmpty) {
      _items = _all;
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final page = await _service.searchBestFit(
        jobId: _jobId,
        text: _searchText,
      );
      if (requestId != _requestId) return;
      _items = page.items;
    } on ApiException catch (e) {
      if (requestId == _requestId) _error = e.message;
    }
    if (requestId != _requestId) return;
    _isLoading = false;
    notifyListeners();
  }

  /// Sends the reasons for a strong match or a not-a-match. Returns an error
  /// message, or null on success.
  Future<String?> sendFeedback(
    BestFitCandidate candidate, {
    required bool isStrongMatch,
    required List<String> options,
    String text = '',
  }) async {
    final errors = validateBestFitFeedback(options);
    if (errors.isNotEmpty) return firstError(errors);
    try {
      await _service.sendBestFitFeedback(
        jobId: candidate.jobId.isEmpty ? _jobId : candidate.jobId,
        professionalId: candidate.numericId,
        isStrongMatch: isStrongMatch,
        options: options,
        text: text.trim(),
      );
      _replace(
        candidate.copyWith(
          isGreyedOut: !isStrongMatch,
          isStrongMatch: isStrongMatch,
        ),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Invites the professional to apply for the job. Returns an error message,
  /// or null on success.
  Future<String?> inviteToApply(
    BestFitCandidate candidate, {
    String message = '',
  }) async {
    final errors = validateInviteToApply(
      jobId: _jobId,
      professionalId: candidate.numericId,
    );
    if (errors.isNotEmpty) return firstError(errors);
    try {
      await _service.inviteToApply(
        jobId: _jobId,
        professionalId: candidate.numericId,
        message: message.trim(),
      );
      _replace(candidate.copyWith(inviteMode: ''));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void _replace(BestFitCandidate updated) {
    List<BestFitCandidate> swap(List<BestFitCandidate> list) => [
      for (final c in list)
        c.professionalId == updated.professionalId ? updated : c,
    ];
    _all = swap(_all);
    _items = swap(_items);
    notifyListeners();
  }
}
