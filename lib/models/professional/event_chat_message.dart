const String _fromNavi = 'navi';
const String _fromUser = 'user';

/// One line of the event registration chat. [toJson] is the entry sent to
/// `/store_chat_answers` (web: `{ message_from, message }`).
class EventChatMessage {
  const EventChatMessage({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;

  Map<String, String> toJson() => {
    'message_from': fromUser ? _fromUser : _fromNavi,
    'message': text,
  };
}
