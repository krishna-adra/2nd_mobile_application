/// One bubble in a chat: Navi's or the user's.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.fromUser,
    required this.time,
  });

  final String text;
  final bool fromUser;

  /// Formatted clock time, e.g. "11:43 PM".
  final String time;
}
