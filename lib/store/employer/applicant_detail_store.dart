import 'package:flutter/foundation.dart';

import '../../models/employer/applicant_detail.dart';
import '../../models/employer/applicant_job.dart';
import '../../models/employer/applicant_status.dart';
import '../../models/employer/interview_invite.dart';
import '../../models/employer/status_action.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/applicant_outreach_service.dart';
import '../../services/employer/applicants_service.dart';
import '../../validate/employer/applicants_validators.dart';
import 'applicants_store.dart';

/// One applicant's profile and the actions on it: shortlist or reject, notes
/// and the interview invitation. Changes are mirrored in [ApplicantsStore].
class ApplicantDetailStore extends ChangeNotifier {
  ApplicantDetailStore(this._service, this._outreach, this._list) {
    _list.addListener(notifyListeners);
  }

  final ApplicantsService _service;
  final ApplicantOutreachService _outreach;
  final ApplicantsStore _list;
  int _requestId = 0;

  ApplicantDetail? _detail;
  bool _isLoading = false;
  bool _isSavingNotes = false;
  bool _isSending = false;
  String? _error;

  ApplicantDetail? get detail => _detail;
  bool get isLoading => _isLoading;
  bool get isSavingNotes => _isSavingNotes;
  bool get isSending => _isSending;
  String? get error => _error;

  /// The decision running for the open applicant, or null.
  StatusAction? get busyAction =>
      _detail == null ? null : _list.busyAction(_detail!.professionalId);

  /// The job the applicant applied to; the invitation is signed with its employer.
  ApplicantJob? get job => _list.job;

  @override
  void dispose() {
    _list.removeListener(notifyListeners);
    super.dispose();
  }

  Future<void> load({
    required String jobId,
    required String professionalId,
  }) async {
    final requestId = ++_requestId;
    _detail = null;
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final detail = await _service.fetchDetail(
        jobId: jobId,
        professionalId: professionalId,
      );
      if (requestId != _requestId) return;
      _detail = detail;
    } on ApiException catch (e) {
      if (requestId == _requestId) _error = e.message;
    }
    if (requestId != _requestId) return;
    _isLoading = false;
    notifyListeners();
  }

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the loaded profile stays.
  String? get refreshError => _refreshError;

  /// Pull-to-refresh: refetches the profile and swaps it in without a
  /// skeleton. With nothing loaded yet it behaves like [load].
  Future<void> refresh({
    required String jobId,
    required String professionalId,
  }) async {
    _refreshError = null;
    if (_detail == null) {
      return load(jobId: jobId, professionalId: professionalId);
    }
    final requestId = ++_requestId;
    try {
      final detail = await _service.fetchDetail(
        jobId: jobId,
        professionalId: professionalId,
      );
      if (requestId != _requestId) return;
      _detail = detail;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      _refreshError = e.message;
    }
    notifyListeners();
  }

  /// Shortlist, un-shortlist, reject or un-reject. Returns an error message or null.
  Future<String?> setStatus(
    ApplicantStatus status, {
    String feedback = '',
    StatusAction? action,
  }) async {
    final current = _detail;
    if (current == null) return null;
    final error = await _list.setStatus(
      current.professionalId,
      status,
      feedback: feedback,
      action: action,
    );
    if (error == null) _detail = current.copyWith(status: status);
    notifyListeners();
    return error;
  }

  /// Saves [notes]; an empty text clears them. Returns an error message or null.
  Future<String?> saveNotes(String notes) async {
    final current = _detail;
    if (current == null) return null;
    final text = notes.trim();
    if (text.isNotEmpty) {
      final errors = validateApplicantNotes(
        jobId: current.jobId,
        professionalId: current.professionalId,
        notes: text,
      );
      if (errors.isNotEmpty) return firstError(errors);
    }
    _isSavingNotes = true;
    notifyListeners();
    try {
      await _service.saveNotes(
        jobId: current.jobId,
        professionalId: current.professionalId,
        notes: text,
      );
      _detail = current.copyWith(notes: text);
      _list.applyLocalNotes(current.professionalId, text);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isSavingNotes = false;
      notifyListeners();
    }
  }

  /// Emails the invitation. Returns an error message or null; on success the
  /// applicant shows as invited.
  Future<String?> sendInvitation(InterviewInvite invite) async {
    final current = _detail;
    if (current == null) return null;
    _isSending = true;
    notifyListeners();
    try {
      await _outreach.inviteToInterview(invite);
      _detail = current.copyWith(isInvited: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}
