import 'package:flutter/foundation.dart';

import '../../models/common/picked_document.dart';
import '../../models/professional/job.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/jobs_service.dart';
import 'jobs_store.dart';

/// Outcome of a job action: [message] is the text to toast.
typedef ActionResult = ({bool ok, String message});

const String _savedStatus = 'saved';
const String _unsavedStatus = 'unsaved';
const String _appliedStatus = 'applied';
const String _notInterestedStatus = 'not_interested';
const String _notInterestedAction = 'not_interested';
const String _feedbackDone = 'Y';

/// Job detail data plus the save, apply and feedback actions, shared by the
/// detail screen and the job cards. Changes are pushed to [JobsStore] so every
/// list stays consistent.
class JobDetailStore extends ChangeNotifier {
  JobDetailStore(this._service, this._lists);

  final JobsService _service;
  final JobsStore _lists;

  final Map<int, Job> _jobs = {};
  final Map<int, Job> _seeds = {};
  final Map<int, Future<void>> _inflight = {};
  final Map<int, String> _errors = {};
  final Map<int, String> _hints = {};
  final Set<int> _loading = {};
  final Set<int> _saving = {};
  final Set<int> _applying = {};

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the loaded job stays on screen.
  String? get refreshError => _refreshError;

  Job? job(int id) => _jobs[id];
  String? errorOf(int id) => _errors[id];
  String? hintOf(int id) => _hints[id];
  bool isLoading(int id) => _loading.contains(id);
  bool isSaving(int id) => _saving.contains(id);
  bool isApplying(int id) => _applying.contains(id);

  /// Fetches the full job (one call, like the web). [seed] (a card's job) is
  /// never shown; it only lends its recommendation context. A job already
  /// loaded this session stays on screen while a silent refresh runs, and a
  /// call for the same id already in flight is shared, not repeated.
  Future<void> load(int id, {Job? seed}) {
    if (seed != null) _seeds[id] = seed;
    // A block body: an arrow would return the future being removed, and
    // whenComplete would wait on itself forever.
    return _inflight[id] ??= _fetch(id).whenComplete(() {
      _inflight.remove(id);
    });
  }

  /// Pull-to-refresh: refetches the job and swaps it in without a skeleton.
  Future<void> refresh(int id) {
    _refreshError = null;
    return load(id);
  }

  Future<void> _fetch(int id) async {
    final isSilent = _jobs.containsKey(id);
    if (!isSilent) _loading.add(id);
    _errors.remove(id);
    if (!isSilent) notifyListeners();
    try {
      final detail = await _service.fetchDetail(id);
      final context = _seeds[id] ?? _jobs[id];
      var loaded = detail.recommendedBy.isEmpty && context != null
          ? detail.copyWith(
              recommendedBy: context.recommendedBy,
              recommendedNotes: context.recommendedNotes,
            )
          : detail;
      if (_lists.hasApplied(id) && !loaded.isApplied) {
        loaded = loaded.copyWith(appliedStatus: _appliedStatus);
      }
      _jobs[id] = loaded;
    } on ApiException catch (e) {
      if (isSilent) {
        _refreshError = e.message;
      } else {
        _errors[id] = e.message;
      }
    } finally {
      _loading.remove(id);
      notifyListeners();
    }
  }

  void _update(Job job) {
    final cached = _jobs[job.id];
    if (cached != null) {
      // A card's job is partial: carry over only the statuses an action changes.
      _jobs[job.id] = cached.copyWith(
        savedStatus: job.savedStatus,
        appliedStatus: job.appliedStatus,
        notInterestedStatus: job.notInterestedStatus,
        feedbackCollected: job.feedbackCollected,
      );
    }
    _lists.replaceJob(job);
    notifyListeners();
  }

  Future<ActionResult> _run(
    Set<int> busy,
    int id,
    Future<ActionResult> Function() action,
  ) async {
    busy.add(id);
    notifyListeners();
    try {
      return await action();
    } on ApiException catch (e) {
      return (ok: false, message: e.message);
    } finally {
      busy.remove(id);
      notifyListeners();
    }
  }

  /// Saves a job. Save-only like the web's job card and detail: a saved job
  /// is not un-saved from here (see [removeSaved]).
  Future<ActionResult> save(Job job) {
    if (job.isSaved) {
      return Future.value((ok: true, message: 'Job already saved'));
    }
    if (_saving.contains(job.id)) return Future.value((ok: false, message: ''));
    return _run(_saving, job.id, () async {
      final message = await _service.save(job.id);
      _update(job.copyWith(savedStatus: _savedStatus));
      return (ok: true, message: message.isEmpty ? 'Job saved' : message);
    });
  }

  /// Removes a job from the Saved list (web: the Remove button on a saved card).
  Future<ActionResult> removeSaved(Job job) {
    return _run(_saving, job.id, () async {
      await _service.unsave(job.id);
      _update(job.copyWith(savedStatus: _unsavedStatus));
      return (ok: true, message: 'Removed from saved jobs');
    });
  }

  Future<ActionResult> apply(
    Job job, {
    List<QuestionAnswer> answers = const [],
    String resumeName = '',
    PickedDocument? resumeFile,
    PickedDocument? coverLetterFile,
    String resumeType = '',
  }) {
    if (_applying.contains(job.id)) {
      return Future.value((ok: false, message: ''));
    }
    if (job.isApplied) {
      return Future.value((ok: true, message: 'Already applied'));
    }
    return _run(_applying, job.id, () async {
      final message = await _service.apply(
        jobId: job.id,
        answers: answers,
        resumeName: resumeName,
        requiresResume: job.requiredResume,
        requiresCoverLetter: job.requiredCoverLetter,
        resumeFile: resumeFile,
        coverLetterFile: coverLetterFile,
        resumeType: resumeType,
      );
      _update(job.copyWith(appliedStatus: _appliedStatus));
      if (job.isRecommended) _lists.removeRecommended(job.id);
      return (
        ok: true,
        message: message.isEmpty ? 'Applied successfully' : message,
      );
    });
  }

  /// Good-match feedback (thumb up) or a not-interested reason (thumb down).
  Future<ActionResult> sendFeedback(
    Job job, {
    required bool isThumbUp,
    required String actionType,
    required List<String> options,
    String text = '',
  }) async {
    try {
      final message = await _service.sendFeedback(
        jobId: job.feedbackJobId,
        isThumbUp: isThumbUp,
        actionType: actionType,
        options: options,
        text: text,
      );
      final isDismissal = actionType == _notInterestedAction;
      _update(
        isDismissal
            ? job.copyWith(notInterestedStatus: _notInterestedStatus)
            : job.copyWith(feedbackCollected: _feedbackDone),
      );
      if (isDismissal) _lists.removeRecommended(job.id);
      return (ok: true, message: message);
    } on ApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  /// Why the job was recommended; cached after the first call unless [force] is set.
  Future<void> loadHint(Job job, {bool force = false}) async {
    if (_hints.containsKey(job.id) && !force) return;
    try {
      _hints[job.id] = await _service.fetchHint(job.feedbackJobId);
    } on ApiException catch (e) {
      _hints[job.id] = e.message;
    }
    notifyListeners();
  }

  /// Public link for sharing; the result's message is the URL on success.
  Future<ActionResult> shareLink(Job job) async {
    try {
      final url = await _service.fetchShareLink(job.shareJobId);
      return (ok: url.isNotEmpty, message: url);
    } on ApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }
}
