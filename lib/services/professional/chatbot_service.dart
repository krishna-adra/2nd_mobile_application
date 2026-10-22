import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';

/// The chatbot widget answers with `error_code: 200` on success.
const int _kChatbotSuccess = 200;
const String _kLanguage = 'English';

/// Navi, the floating assistant (web: `handle_chatbot_api` -> `/chat_bot_widget`).
class ChatbotService {
  ChatbotService(this._api);

  final ApiClient _api;

  /// [flag] is `init`, `step` or `close`. Returns Navi's reply text (empty for `close`).
  Future<String> send({
    required String flag,
    required int sessionId,
    String message = '',
    String plan = '',
    int rating = 0,
    String feedback = '',
  }) async {
    final res = await _api.post(
      ApiEndpoints.chatBotWidget,
      body: {
        'flag': flag,
        'rating': rating,
        'feedback': feedback,
        'language': _kLanguage,
        'msg': message.trim(),
        'session_id': sessionId,
        'plan': plan,
      },
    );
    if (res.errorCode != _kChatbotSuccess) {
      throw ApiException(
        res.message.isEmpty
            ? 'Navi could not answer. Please try again.'
            : res.message,
        code: res.errorCode,
      );
    }
    final data = res.data;
    return data is Map ? (data['message'] ?? '').toString() : '';
  }
}
