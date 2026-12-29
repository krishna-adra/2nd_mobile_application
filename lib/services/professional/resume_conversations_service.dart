import '../../models/professional/resume_builder/conversation_models.dart';
import '../../models/professional/resume_builder/resume_agent_reply.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';

const int _kSuccess = 200;

Map<String, dynamic> _map(Object? data) =>
    data is Map<String, dynamic> ? data : const {};

ApiResponse _ok(ApiResponse res, String fallback) {
  if (res.errorCode == _kSuccess) return res;
  throw ApiException(res.message.isEmpty ? fallback : res.message);
}

/// Earlier Navi conversations (web: `services/professional/resume_conversations.js`).
class ResumeConversationsService {
  ResumeConversationsService(this._api);

  final ApiClient _api;

  /// Earlier conversations, newest first.
  Future<List<ResumeConversation>> list() async {
    final res = _ok(
      await _api.get(ApiEndpoints.resumeAgentConversations),
      'Could not load your previous conversations.',
    );
    final items = _map(res.data)['conversations'];
    return (items is List ? items : const [])
        .whereType<Map<String, dynamic>>()
        .map(ResumeConversation.fromJson)
        .toList();
  }

  /// One conversation, read-only.
  Future<List<ConversationMessage>> messages(String sessionId) async {
    final res = _ok(
      await _api.get(
        ApiEndpoints.resumeAgentConversationMessages,
        query: {'session_id': sessionId},
      ),
      'Could not open that conversation.',
    );
    final items = _map(res.data)['messages'];
    return (items is List ? items : const [])
        .whereType<Map<String, dynamic>>()
        .map(ConversationMessage.fromJson)
        .toList();
  }

  /// Continues an earlier conversation (also Undo after Clear).
  Future<ResumeAgentReply> reopen(String sessionId) async {
    final res = _ok(
      await _api.post(
        ApiEndpoints.resumeAgentConversationReopen,
        body: {'session_id': sessionId},
      ),
      'Could not open that conversation.',
    );
    return ResumeAgentReply.fromJson(_map(res.data));
  }

  /// CDN path of the resume made in an earlier conversation.
  Future<String> download(String sessionId, {String format = 'pdf'}) async {
    final res = _ok(
      await _api.post(
        ApiEndpoints.resumeAgentConversationDownload,
        body: {
          'session_id': sessionId,
          'format': format,
          'accuracy_confirmed': true,
        },
      ),
      'Something went wrong. Please try again.',
    );
    return _map(res.data)['generated_resume']?.toString() ?? '';
  }

  /// Back after a long break: `continue` or `new`.
  Future<ResumeAgentReply> resumeChoice(String choice) async {
    final res = _ok(
      await _api.post(
        ApiEndpoints.resumeAgentResumeChoice,
        body: {'choice': choice},
      ),
      'Something went wrong. Please try again.',
    );
    return ResumeAgentReply.fromJson(_map(res.data));
  }
}
