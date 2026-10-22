import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/employer/pool_invite_job.dart';
import '../../models/employer/pool_professional.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_pool_service.dart';
import '../../validate/employer/pool_validators.dart';

const String _kPoolInviteSource = 'pool_page';

/// Everything done to one pool professional: opening the full profile, the
/// invite-to-apply sheet and the share link.
class PoolCandidateStore extends ChangeNotifier {
  PoolCandidateStore(this._service);

  final EmployerPoolService _service;

  PoolProfessional? _professional;
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _request = 0;

  /// The profile being viewed: the list summary, then the full profile.
  PoolProfessional? get professional => _professional;
  bool get isLoading => _loading;
  bool get isOffline => _offline;
  String? get error => _error;

  /// Starts viewing [summary] and loads its full profile.
  Future<void> open(PoolProfessional summary) async {
    final token = ++_request;
    _professional = summary;
    _loading = true;
    _error = null;
    _offline = false;
    notifyListeners();
    try {
      final detail = await _service.fetchProfile(summary.professionalId);
      if (token == _request) _professional = summary.merge(detail);
    } on ApiException catch (e) {
      if (token == _request) _error = e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (token == _request) _offline = true;
    } finally {
      if (token == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the loaded profile stays.
  String? get refreshError => _refreshError;

  /// Pull-to-refresh: refetches the full profile and swaps it in without a
  /// skeleton. After an error, or when [summary] is not the open profile, it
  /// behaves like [open].
  Future<void> refresh(PoolProfessional summary) async {
    _refreshError = null;
    final current = _professional;
    if (current == null ||
        current.professionalId != summary.professionalId ||
        _error != null ||
        _offline) {
      return open(summary);
    }
    final token = ++_request;
    try {
      final detail = await _service.fetchProfile(summary.professionalId);
      if (token == _request) _professional = summary.merge(detail);
    } on ApiException catch (e) {
      if (token == _request) _refreshError = e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (token == _request) _refreshError = kOfflineMessage;
    } finally {
      if (token == _request) notifyListeners();
    }
  }

  /// Job posts to invite [professionalId] to; throws [ApiException] on failure.
  Future<List<PoolInviteJob>> inviteJobs(String professionalId) =>
      _service.fetchInviteJobs(professionalId);

  /// Sends the invite; resolves to an error message, or null on success.
  Future<String?> invite({
    required PoolProfessional professional,
    required String? jobId,
    required String message,
  }) async {
    final errors = validatePoolInvite(
      jobId: jobId,
      professionalId: professional.numericId,
    );
    if (errors.isNotEmpty) return errors.values.first;
    try {
      await _service.invite(
        numericId: professional.numericId,
        jobId: jobId!,
        message: message,
        inviteFrom: _kPoolInviteSource,
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      return kOfflineMessage;
    }
  }

  /// Public link to share; throws [ApiException] on failure.
  Future<String> shareLink(PoolProfessional professional) =>
      _service.fetchShareLink(professional.numericId);
}
