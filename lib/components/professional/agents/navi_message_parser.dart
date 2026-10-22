/// Navi's reply split into readable text and tappable quick replies.
typedef NaviParsedMessage = ({String text, List<String> options});

final RegExp _markdownLink = RegExp(r'\[([^\]]+)\]\((https?://[^)]+)\)');
final RegExp _lineBreakTag = RegExp(r'<br\s*/?>', caseSensitive: false);
final RegExp _htmlTag = RegExp(r'<[^>]+>');
final RegExp _codeFence = RegExp(r'```[a-zA-Z]*\s*');
final RegExp _optionLine = RegExp(r'^[A-Z]\.\s+(.+)$');

/// Mirrors the web's `chat_message_parser`: markdown links keep their label,
/// HTML tags are dropped, and "A. text" lines become quick replies.
NaviParsedMessage parseNaviMessage(String raw) {
  final cleaned = raw
      .replaceAllMapped(_markdownLink, (m) => m[1]!)
      .replaceAll(_lineBreakTag, '\n')
      .replaceAll(_codeFence, '')
      .replaceAll(_htmlTag, '')
      .replaceAll(r'\n', '\n')
      .trim();

  final options = <String>[];
  final lines = <String>[];
  for (final line in cleaned.split('\n')) {
    final match = _optionLine.firstMatch(line.trim());
    if (match == null) {
      lines.add(line);
    } else {
      options.add(match[1]!.trim());
    }
  }
  return (text: lines.join('\n').trim(), options: options);
}
