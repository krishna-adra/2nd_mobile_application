final RegExp _lineBreaks = RegExp(
  r'<\s*(br\s*/?|/p|/div|/h[1-6]|/ul|/ol)\s*>',
  caseSensitive: false,
);
final RegExp _listItem = RegExp(r'<\s*li[^>]*>', caseSensitive: false);
final RegExp _tags = RegExp(r'<[^>]*>');
final RegExp _extraBlankLines = RegExp(r'\n{3,}');
final RegExp _numericEntity = RegExp(r'&#(\d+);');

const Map<String, String> _entities = {
  '&nbsp;': ' ',
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&apos;': "'",
  '&rsquo;': '’',
  '&lsquo;': '‘',
  '&ndash;': '–',
  '&mdash;': '—',
};

/// Turns the HTML an employer's editor produces into readable plain text:
/// paragraphs and list items become lines, tags are dropped and common
/// entities decoded. Text is never rendered as markup, so nothing in the
/// source can execute.
String htmlToPlainText(String html) {
  var text = html
      .replaceAll(_lineBreaks, '\n')
      .replaceAll(_listItem, '\n• ')
      .replaceAll(_tags, '');
  _entities.forEach((entity, value) => text = text.replaceAll(entity, value));
  text = text.replaceAllMapped(
    _numericEntity,
    (m) => String.fromCharCode(int.parse(m.group(1)!)),
  );
  return text.replaceAll(_extraBlankLines, '\n\n').trim();
}
