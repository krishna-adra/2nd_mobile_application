import 'package:flutter/foundation.dart';

import '../../models/professional/scout_job.dart';
import '../../models/professional/scout_past_search.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/scout_service.dart';

const int _kFirstPage = 1;

/// Past searches and saved jobs of Job Scout (web: the "Past Searches" and
/// "Saved" pages under `career_copilots/display`).
class ScoutArchiveStore extends ChangeNotifier {
  ScoutArchiveStore(this._service);

  final ScoutService _service;

  List<ScoutPastDay> _days = [];
  int _pastPage = _kFirstPage;
  int _pastTotalPages = 0;
  bool _pastLoading = false;
  String? _pastError;

  List<ScoutJob> _saved = [];
  int _savedPage = _kFirstPage;
  int _savedTotalPages = 0;
  String _savedSearch = '';
  bool _savedLoading = false;
  String? _savedError;
  Object? _removingId;
  Object? _feedbackId;

  List<ScoutPastDay> get days => List.unmodifiable(_days);
  bool get isPastLoading => _pastLoading;
  String? get pastError => _pastError;
  bool get hasMorePast => _pastPage < _pastTotalPages;

  List<ScoutJob> get savedJobs => List.unmodifiable(_saved);
  bool get isSavedLoading => _savedLoading;
  String? get savedError => _savedError;
  String get savedSearch => _savedSearch;
  bool get hasMoreSaved => _savedPage < _savedTotalPages;
  Object? get removingId => _removingId;
  Object? get feedbackId => _feedbackId;

  /// Loads the first page, or the next one when [more] is true.
  Future<void> loadPast({bool more = false}) async {
    if (_pastLoading) return;
    final page = more ? _pastPage + 1 : _kFirstPage;
    _pastLoading = true;
    _pastError = null;
    notifyListeners();
    try {
      final result = await _service.fetchPastSearches(page: page);
      _days = more ? [..._days, ...result.days] : result.days;
      _pastPage = page;
      _pastTotalPages = result.totalPages;
    } on ApiException catch (e) {
      _pastError = e.message;
    } finally {
      _pastLoading = false;
      notifyListeners();
    }
  }

  /// Loads saved jobs for [search] (empty for all), or the next page when [more] is true.
  Future<void> loadSaved({String? search, bool more = false}) async {
    if (_savedLoading) return;
    if (search != null) _savedSearch = search.trim();
    final page = more ? _savedPage + 1 : _kFirstPage;
    _savedLoading = true;
    _savedError = null;
    notifyListeners();
    try {
      final result = await _service.fetchSavedJobs(
        page: page,
        search: _savedSearch,
      );
      _saved = more ? [..._saved, ...result.jobs] : result.jobs;
      _savedPage = page;
      _savedTotalPages = result.totalPages;
    } on ApiException catch (e) {
      _savedError = e.message;
    } finally {
      _savedLoading = false;
      notifyListeners();
    }
  }

  /// Un-saves [job] and reloads the current list; returns an error message or null.
  Future<String?> removeSaved(ScoutJob job) async {
    _removingId = job.id;
    notifyListeners();
    try {
      await _service.setSaved(job.id, save: false);
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _removingId = null;
      notifyListeners();
    }
    await loadSaved();
    return null;
  }

  /// Records a thumbs up/down on a saved [job]; returns an error message or null.
  Future<String?> sendFeedback(
    ScoutJob job, {
    required String thumb,
    List<String> reasons = const [],
  }) async {
    _feedbackId = job.id;
    notifyListeners();
    try {
      await _service.sendFeedback(job.id, thumb: thumb, reasons: reasons);
      _saved = [
        for (final j in _saved)
          j.id == job.id ? j.copyWith(thumb: thumb, thumbReasons: reasons) : j,
      ];
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _feedbackId = null;
      notifyListeners();
    }
  }

  /// Logs a past-search download.
  Future<void> logDownload(String searchId) async {
    try {
      await _service.logDownload(searchId: searchId, pageFrom: 'past_result');
    } on ApiException {
      // Logging is analytics only; the export itself already succeeded.
    }
  }
}
