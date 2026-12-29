import 'dart:collection' show UnmodifiableListView;
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/professional/chat_message.dart';
import '../../models/professional/scout_job.dart';
import '../../models/professional/scout_search.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/scout_service.dart';
import '../../utils/scout_message_html.dart';

const Duration _kPollInterval = Duration(seconds: 10);
const int _kMaxPollAttempts = 30;
const String _kRunsUsedUp =
    'You’ve used all your runs for today. Your runs will reset at 12:00 AM.';

/// One search attempt. Cancelling stops its pending poll timer and makes any
/// in-flight response get ignored (web: `pollToken`).
class _SearchToken {
  bool cancelled = false;
  Timer? timer;

  void cancel() {
    cancelled = true;
    timer?.cancel();
    timer = null;
  }
}

/// State of the Job Scout chat and its search (web: `career_copilots` page
/// state plus `handle_get_copilot_jobs`). Lives above the screens so the chat
/// survives opening past searches and coming back.
class ScoutStore extends ChangeNotifier {
  ScoutStore(this._service);

  final ScoutService _service;

  final List<ChatMessage> _messages = [];
  List<ScoutJob> _jobs = [];
  _SearchToken? _token;
  int _epoch = 0;
  String _sessionId = '';
  String _searchId = '';
  int _remainingRuns = 0;
  bool _started = false;
  bool _botTyping = false;
  bool _isReady = false;
  bool _gettingJob = false;
  bool _showJobs = false;
  bool _searchCompleted = false;
  bool _searchTimedOut = false;
  bool _useProfile = false;
  String _resultType = resultTypeBest;
  Object? _savingId;
  Object? _feedbackId;
  String? _error;
  Future<void> Function()? _retryAction;
  ScoutFilterResults _filters = ScoutFilterResults.none;
  bool _chatCompleted = false;
  String _jobRole = '';
  List<String> _selectedOptions = const [];

  /// Asks the user to confirm the last run of the day; set by the Job Scout
  /// screen. Null means no confirmation (tests, headless use).
  Future<bool> Function()? confirmLastRun;

  List<ChatMessage> get messages => UnmodifiableListView(_messages);
  List<ScoutJob> get jobs => UnmodifiableListView(_jobs);
  int get remainingRuns => _remainingRuns;
  bool get isBotTyping => _botTyping;
  bool get isReadyToSearch => _isReady;
  bool get isSearching => _gettingJob;
  bool get showJobs => _showJobs;
  bool get searchCompleted => _searchCompleted;
  bool get searchTimedOut => _searchTimedOut;
  bool get useProfile => _useProfile;
  String get resultType => _resultType;
  String get searchId => _searchId;
  String? get error => _error;
  ScoutFilterResults get filters => _filters;
  bool get chatCompleted => _chatCompleted;
  String get jobRole => _jobRole;
  List<String> get selectedOptions => _selectedOptions;

  /// Whether the filter flow splits the results into "Filtered" and "Other".
  bool get hasFilterResults => _filters.isActive;

  /// Jobs shown in the tab: the filtered ones (or the other ones) while the
  /// filter flow is active, else every job.
  int get displayedCount =>
      _filters.isActive ? _filters.displayedCount : _jobs.length;

  /// True while Navi's last message waits for "Confirm & Search"; the answer
  /// box stays locked until the user presses it (web: `is_confirm_pending`).
  bool get isConfirmPending =>
      _messages.isNotEmpty &&
      !_messages.last.fromUser &&
      isScoutConfirmPending(_messages.last.text);

  bool get isOutOfRuns => _started && !_botTyping && _remainingRuns == 0;
  Object? get savingId => _savingId;
  Object? get feedbackId => _feedbackId;

  /// Jobs flagged as `best` or `other`; both empty when the backend does not split results.
  int countOf(String type) => _jobs.where((j) => j.resultType == type).length;
  bool get hasResultTypes =>
      countOf(resultTypeBest) + countOf(resultTypeOther) > 0;

  /// Jobs for the active filter chip, or all jobs when results are not split.
  List<ScoutJob> get visibleJobs => hasResultTypes
      ? _jobs.where((j) => j.resultType == _resultType).toList()
      : UnmodifiableListView(_jobs);

  /// Loads the run allowance, then starts the chat. Does nothing once started.
  Future<void> start() async {
    if (_started || _botTyping) return;
    final epoch = _epoch;
    _error = null;
    _botTyping = true;
    notifyListeners();
    try {
      final usage = await _service.fetchUsage();
      if (epoch != _epoch) return;
      _remainingRuns = usage.remaining;
      await _initChat(epoch);
      if (epoch == _epoch) _started = true;
    } on ApiException catch (e) {
      if (epoch != _epoch) return;
      _error = e.message;
      _retryAction = start;
    } finally {
      if (epoch == _epoch) {
        _botTyping = false;
        notifyListeners();
      }
    }
  }

  Future<void> _initChat(int epoch) async {
    final turn = await _service.chat(flag: 'init');
    if (epoch != _epoch) return;
    _sessionId = turn.sessionId;
    _isReady = turn.isComplete;
    _messages.add(
      ChatMessage(
        text: _remainingRuns == 0 ? _kRunsUsedUp : turn.message,
        fromUser: false,
        time: '',
      ),
    );
  }

  /// Returns false when [text] is empty so the screen can flag the field.
  /// An empty field with picked options sends those options as one answer.
  Future<bool> sendMessage(String text) async {
    var message = text.trim();
    if (message.isEmpty && _selectedOptions.isNotEmpty) {
      message = joinScoutAnswer(_selectedOptions);
    }
    if (message.isEmpty) return false;
    if (_botTyping || (_remainingRuns == 0 && !_showJobs)) return true;
    _selectedOptions = const [];
    _messages.add(ChatMessage(text: message, fromUser: true, time: ''));
    await _requestStep(message);
    return true;
  }

  /// Adds or removes [value] from the picked options of a multi-select question.
  void toggleOption(String value) {
    if (_botTyping || value.isEmpty) return;
    _selectedOptions = toggleScoutOption(_selectedOptions, value);
    notifyListeners();
  }

  /// A single-select option was tapped: it is sent as the user's answer.
  /// "Start Over" restarts the chat; "Confirm & Search" on the last run asks
  /// for confirmation first.
  Future<void> selectOption(String value) async {
    if (value.isEmpty || _botTyping) return;
    if (value == kScoutStartOverValue) {
      await clear();
      return;
    }
    var confirmed = false;
    if (value == kScoutConfirmValue && _remainingRuns == 1) {
      if (!await _confirmLast()) return;
      confirmed = true;
    }
    _selectedOptions = const [];
    _messages.add(ChatMessage(text: value, fromUser: true, time: ''));
    await _requestStep(value, confirmed: confirmed);
  }

  Future<bool> _confirmLast() async {
    final ask = confirmLastRun;
    return ask == null || await ask();
  }

  Future<void> _requestStep(String message, {bool confirmed = false}) async {
    final epoch = _epoch;
    _botTyping = true;
    _error = null;
    notifyListeners();
    var queued = false;
    try {
      final turn = await _service.chat(
        flag: 'step',
        sessionId: _sessionId,
        message: message,
      );
      if (epoch != _epoch) return;
      _isReady = turn.isComplete;
      _filters = turn.filters;
      _chatCompleted = turn.chatCompleted;
      if (turn.searchId.isNotEmpty && _searchId.isEmpty) {
        _searchId = turn.searchId;
      }
      queued = turn.isQueued;
      _messages.add(ChatMessage(text: turn.message, fromUser: false, time: ''));
    } on ApiException catch (e) {
      if (epoch != _epoch) return;
      _error = e.message;
      _retryAction = () => _requestStep(message, confirmed: confirmed);
    } finally {
      if (epoch == _epoch) {
        _botTyping = false;
        notifyListeners();
      }
    }
    if (queued && epoch == _epoch) await runSearch(skipConfirm: confirmed);
  }

  /// Repeats whatever call last failed (start, a chat message or the search).
  Future<void> retry() async {
    final action = _retryAction;
    if (action == null) return;
    _retryAction = null;
    _error = null;
    await action();
  }

  void setUseProfile(bool value) {
    _useProfile = value;
    notifyListeners();
  }

  void selectResultType(String type) {
    _resultType = type;
    notifyListeners();
  }

  /// Runs the search for the current chat session, cancelling any earlier one.
  Future<void> runSearch({bool skipConfirm = false}) async {
    if (!skipConfirm && _remainingRuns == 1 && !await _confirmLast()) return;
    _token?.cancel();
    final token = _SearchToken();
    _token = token;
    _jobs = [];
    _filters = ScoutFilterResults.none;
    _gettingJob = true;
    _showJobs = false;
    _searchTimedOut = false;
    _searchCompleted = false;
    _error = null;
    notifyListeners();
    try {
      final start = await _service.startSearch(
        sessionId: _sessionId,
        fromProfile: _useProfile,
      );
      if (token.cancelled) return;
      final direct = start.jobs;
      if (direct != null) {
        _finishDirect(direct);
      } else {
        _searchId = start.searchId;
        await _poll(token, 0);
      }
    } on ApiException catch (e) {
      if (token.cancelled) return;
      _error = e.message;
      _retryAction = () => runSearch(skipConfirm: true);
      _gettingJob = false;
      notifyListeners();
    }
  }

  void _finishDirect(List<ScoutJob> jobs) {
    _jobs = jobs;
    _filters = ScoutFilterResults.none;
    _decrementRuns(onlyIf: jobs.isNotEmpty);
    _resultType = jobs.any((j) => j.resultType == resultTypeBest)
        ? resultTypeBest
        : resultTypeOther;
    _showJobs = true;
    _searchCompleted = true;
    _gettingJob = false;
    notifyListeners();
  }

  Future<void> _poll(_SearchToken token, int attempt) async {
    if (token.cancelled) return;
    try {
      final result = await _service.pollSearch(_searchId);
      if (token.cancelled) return;
      switch (result.outcome) {
        case ScoutPollOutcome.restart:
          token.cancel();
          await runSearch(skipConfirm: true);
        case ScoutPollOutcome.pending:
          if (result.jobs.isNotEmpty) {
            // Show the jobs found so far while the search keeps running.
            _jobs = result.jobs;
            _showJobs = true;
            notifyListeners();
          }
          _schedulePoll(token, attempt);
        case ScoutPollOutcome.stopped:
          _gettingJob = false;
          notifyListeners();
        case ScoutPollOutcome.finished:
          await _finishPolled(token, result);
      }
    } on ApiException catch (e) {
      if (token.cancelled) return;
      _error = e.message;
      _retryAction = () => runSearch(skipConfirm: true);
      _decrementRuns();
      _gettingJob = false;
      notifyListeners();
    }
  }

  void _schedulePoll(_SearchToken token, int attempt) {
    if (attempt >= _kMaxPollAttempts) {
      _gettingJob = false;
      _searchTimedOut = true;
      _decrementRuns();
      notifyListeners();
      return;
    }
    token.timer = Timer(_kPollInterval, () {
      token.timer = null;
      _poll(token, attempt + 1);
    });
  }

  Future<void> _finishPolled(_SearchToken token, ScoutPollResult result) async {
    _jobs = result.jobs;
    _filters = result.filters;
    _jobRole = result.jobRole;
    if (result.message.trim().isNotEmpty) {
      _messages.add(
        ChatMessage(text: result.message, fromUser: false, time: ''),
      );
    }
    _showJobs = true;
    _searchCompleted = true;
    _gettingJob = false;
    _decrementRuns();
    notifyListeners();
    try {
      final usage = await _service.fetchUsage();
      if (!token.cancelled) _remainingRuns = usage.remaining;
    } on ApiException {
      // Keep the local count; the next chat start reloads the real allowance.
    }
    notifyListeners();
  }

  void _decrementRuns({bool onlyIf = true}) {
    if (onlyIf && _remainingRuns > 0) _remainingRuns -= 1;
  }

  /// Wipes the chat and results and starts a fresh session.
  Future<void> clear() async {
    reset();
    await start();
  }

  /// Returns the conversation to its initial state (web: the career_copilots
  /// layout unmounting). Cancels the search and makes any in-flight chat or
  /// search response get ignored. Past searches and saved jobs live on the
  /// server and in [ScoutArchiveStore], so they are untouched. Pass
  /// `notify: false` when called while the widget tree is being torn down.
  void reset({bool notify = true}) {
    _epoch++;
    _token?.cancel();
    _token = null;
    _messages.clear();
    _jobs = [];
    _filters = ScoutFilterResults.none;
    _chatCompleted = false;
    _jobRole = '';
    _selectedOptions = const [];
    _sessionId = '';
    _searchId = '';
    _isReady = false;
    _botTyping = false;
    _gettingJob = false;
    _showJobs = false;
    _searchCompleted = false;
    _searchTimedOut = false;
    _started = false;
    _useProfile = false;
    _resultType = resultTypeBest;
    _savingId = null;
    _feedbackId = null;
    _error = null;
    _retryAction = null;
    if (notify) notifyListeners();
  }

  /// Saves [job]; returns an error message or null.
  Future<String?> saveJob(ScoutJob job) async {
    _savingId = job.id;
    notifyListeners();
    try {
      await _service.setSaved(job.id, save: true);
      _replace(job.copyWith(isSaved: true));
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _savingId = null;
      notifyListeners();
    }
  }

  /// Records a thumbs up/down on [job]; returns an error message or null.
  Future<String?> sendFeedback(
    ScoutJob job, {
    required String thumb,
    List<String> reasons = const [],
  }) async {
    _feedbackId = job.id;
    notifyListeners();
    try {
      await _service.sendFeedback(job.id, thumb: thumb, reasons: reasons);
      _replace(job.copyWith(thumb: thumb, thumbReasons: reasons));
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _feedbackId = null;
      notifyListeners();
    }
  }

  void _replace(ScoutJob updated) {
    ScoutJob swap(ScoutJob j) => j.id == updated.id ? updated : j;
    _jobs = [for (final j in _jobs) swap(j)];
    if (_filters.isActive) _filters = _filters.mapJobs(swap);
  }

  /// Records that the user opened the Agents tab (web: `copilot_page_visit_log`).
  Future<void> logTabVisit() async {
    try {
      await _service.logTabVisit();
    } on ApiException {
      // Visit logging is analytics only and must never interrupt the user.
    }
  }

  /// Logs a results download for the current search.
  Future<void> logDownload() async {
    try {
      await _service.logDownload(searchId: _searchId, pageFrom: 'job_scout');
    } on ApiException {
      // Logging is analytics only; the export itself already succeeded.
    }
  }

  @override
  void dispose() {
    _token?.cancel();
    super.dispose();
  }
}
