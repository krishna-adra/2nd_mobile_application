/// How an interview invitation tells the applicant to pick a time.
enum InviteSchedule {
  /// The employer pastes a booking link (web `link`).
  link('link'),

  /// The employer has no link and lists availability (web `availability`).
  availability('availability');

  const InviteSchedule(this.value);

  /// The key of the matching message template.
  final String value;
}

final RegExp _linkSentence = RegExp(
  r'(select a time slot that works best for you:\s*)([\s\S]*?)(\.)(?=\n)',
  caseSensitive: false,
);
final RegExp _paragraphBreak = RegExp(r'\n\s*\n');

/// Builds and edits the invitation text. Ports the web's
/// `upsertMeetingUrlInInviteMessage`; the app edits plain text and sends HTML
/// like the web's rich editor does.
abstract final class InterviewMessage {
  /// Replaces every `{key}` of [template] with its value in [values].
  static String fill(String template, Map<String, String> values) {
    var text = template;
    values.forEach((key, value) => text = text.replaceAll('{$key}', value));
    return text;
  }

  /// Puts [url] where the booking link goes, or [placeholder] when it is empty.
  static String withMeetingUrl(String message, String url, String placeholder) {
    final replacement = url.trim().isEmpty ? placeholder : url.trim();
    final text = message.contains(placeholder)
        ? message.replaceAll(placeholder, replacement)
        : message;
    if (!_linkSentence.hasMatch(text)) return text;
    return text.replaceFirstMapped(
      _linkSentence,
      (m) => '${m[1]}$replacement${m[3]}',
    );
  }

  /// Plain text to the HTML the backend mails: blank lines split paragraphs,
  /// single line breaks become `<br/>`.
  static String toHtml(String text) {
    final paragraphs = text
        .trim()
        .split(_paragraphBreak)
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty);
    return paragraphs
        .map((p) => '<p>${_escape(p).replaceAll('\n', '<br/>')}</p>')
        .join('<br/>');
  }

  static String _escape(String raw) => raw
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}
