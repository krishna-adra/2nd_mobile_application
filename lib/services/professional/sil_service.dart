import '../../utils/token_storage.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';

/// Job lists that report to SIL (web: `SURFACES` in `services/professional/sil.js`).
const String silSurfaceAll = 'all_jobs';
const String silSurfaceRecommended = 'recommended_jobs';
const String silSurfaceSaved = 'saved_jobs';
const Set<String> kSilSurfaces = {
  silSurfaceAll,
  silSurfaceRecommended,
  silSurfaceSaved,
};

const String silEventItemClicked = 'item_clicked';
const String silEventApplyClicked = 'apply_clicked';
const String silReasonLogout = 'logout';
const String silReasonForcedLogout = 'forced_logout';

/// The job card the user last tapped. [pending] stays true until the job's
/// details have been requested.
class _SilClick {
  _SilClick(this.jobId, this.surface, this.position);

  final String jobId;
  final String surface;
  final int position;
  bool pending = true;
}

/// SIL raw events: what a professional does with a job (web: `sil.js`).
/// Tracking never shows an error and never blocks an action, so every call
/// swallows its failures. Calls use the stored professional token directly
/// (never renewed, never ending the session).
class SilService {
  SilService(this._api, {Future<String?> Function()? readToken})
    : _readToken = readToken; // ignore: prefer_initializing_formals

  /// Builds a service that reads the professional token from [tokens].
  factory SilService.withTokens(ApiClient api, TokenStorage tokens) =>
      SilService(api, readToken: () => tokens.readAccess());

  final ApiClient _api;
  final Future<String?> Function()? _readToken;
  _SilClick? _lastClick;

  /// A card's place in the whole result list, from 0 (web: `list_position`).
  static int listPosition(int index, {int pageNumber = 0, int pageSize = 0}) =>
      pageNumber * pageSize + index;

  /// Body of `POST /sil/events`.
  static Map<String, dynamic> eventBody(
    String event,
    Object jobId, {
    Map<String, dynamic> properties = const {},
    Map<String, dynamic> sil = const {},
  }) => {'event': event, 'job_id': jobId, 'properties': properties, 'sil': sil};

  /// Body of `POST /sil/session_end`.
  static Map<String, dynamic> sessionEndBody(String reason) => {
    'reason': reason,
  };

  Future<void> _post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final bearer = token ?? await _readToken?.call();
      if (bearer == null || bearer.isEmpty) return;
      await _api.post(
        path,
        body: body,
        authHeaders: {'Authorization': 'Bearer $bearer'},
      );
    } on Object {
      // Tracking must never interrupt the user.
    }
  }

  /// Reports a page event ("item_clicked" or "apply_clicked") for a job.
  Future<void> sendEvent(
    String event,
    Object jobId, {
    Map<String, dynamic> properties = const {},
    Map<String, dynamic> sil = const {},
  }) => _post(
    ApiEndpoints.silEvents,
    eventBody(event, jobId, properties: properties, sil: sil),
  );

  /// Reports the end of the session. Call it before the token is cleared and
  /// pass the token that was read then.
  Future<void> sendSessionEnd(String reason, {String? token}) =>
      _post(ApiEndpoints.silSessionEnd, sessionEndBody(reason), token: token);

  /// Remembers a job card tap until the job's details are requested.
  void recordClick({
    required Object jobId,
    required String surface,
    required int position,
  }) => _lastClick = _SilClick('$jobId', surface, position);

  /// The `sil` field for a details request caused by a tap, once; null for any
  /// other load (web: `take_sil_click`).
  Map<String, dynamic>? takeClick(Object jobId) {
    final click = _lastClick;
    if (click == null || !click.pending || click.jobId != '$jobId') return null;
    click.pending = false;
    return {
      'surface': click.surface,
      'position': click.position,
      'user_click': true,
    };
  }

  /// Where an action on this job (save, apply, feedback) happened (web:
  /// `get_sil_context`). [surface] is the list the screen was opened from.
  Map<String, dynamic> context(Object jobId, {String? surface}) {
    final click = _lastClick;
    final active = surface != null && kSilSurfaces.contains(surface)
        ? surface
        : (click != null && click.jobId == '$jobId' ? click.surface : null);
    final clicked =
        click != null && click.jobId == '$jobId' && click.surface == active;
    return {'surface': ?active, if (clicked) 'position': click.position};
  }
}
