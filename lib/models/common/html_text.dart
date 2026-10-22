final RegExp _tag = RegExp(r'<[^>]*>');
final RegExp _blockEnd = RegExp(
  r'</(p|div|li|h[1-6])>|<br\s*/?>',
  caseSensitive: false,
);
final RegExp _blankRuns = RegExp(r'\n{3,}');

/// Flattens the rich-text HTML the web renders with Quill into plain text.
String htmlToPlainText(String html) {
  return html
      .replaceAll(_blockEnd, '\n')
      .replaceAll(_tag, '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(_blankRuns, '\n\n')
      .trim();
}
