import '../models/employer/rich_line.dart';

const int _kFlagsNone = 0;
const Set<String> _kLinkSchemes = {'http', 'https', 'mailto'};
final RegExp _tagPattern = RegExp(
  r'<(/?)([a-zA-Z][a-zA-Z0-9]*)([^>]*)>|([^<]+)|<',
);
final RegExp _hrefPattern = RegExp(
  r'''href\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  caseSensitive: false,
);
final RegExp _numericEntity = RegExp(r'&#(\d+);');
const Map<String, String> _entities = {
  '&nbsp;': ' ',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&amp;': '&',
};

/// Whether [url] may be stored as a link: only web and mail addresses.
bool isSafeLink(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null &&
      _kLinkSchemes.contains(uri.scheme.toLowerCase()) &&
      (uri.hasAuthority || uri.scheme == 'mailto');
}

String _decode(String text) {
  var out = text;
  _entities.forEach((entity, value) {
    if (entity != '&amp;') out = out.replaceAll(entity, value);
  });
  out = out.replaceAllMapped(
    _numericEntity,
    (m) => String.fromCharCode(int.parse(m.group(1)!)),
  );
  return out.replaceAll('&amp;', '&');
}

String _escape(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Reads the HTML the web's editor (Quill) saves into lines. Understands
/// paragraphs, headings (bold), bullet and numbered lists, bold, italic,
/// underline and links; any other tag is dropped and its text kept. Text is
/// never treated as markup.
List<RichLine> parseJobHtml(String html) {
  final lines = <RichLine>[];
  var runs = <RichRun>[];
  var kind = LineKind.paragraph;
  var flags = _kFlagsNone;
  var heading = false;
  String? href;
  final lists = <LineKind>[];
  var open = false;

  void endLine() {
    if (open) lines.add(RichLine(kind: kind, runs: runs));
    runs = [];
    open = false;
  }

  void addText(String text) {
    if (text.isEmpty || (text.trim().isEmpty && runs.isEmpty)) return;
    open = true;
    runs.add(
      RichRun(text, flags: flags | (heading ? kBoldFlag : 0), href: href),
    );
  }

  for (final m in _tagPattern.allMatches(html)) {
    final text = m.group(4);
    if (text != null) {
      addText(_decode(text.replaceAll(RegExp(r'[\r\n]+'), ' ')));
      continue;
    }
    final name = m.group(2)?.toLowerCase();
    if (name == null) continue;
    final closing = m.group(1) == '/';
    final attrs = m.group(3) ?? '';
    switch (name) {
      case 'p' || 'div':
        endLine();
        kind = lists.isEmpty ? LineKind.paragraph : lists.last;
        if (!closing) open = true;
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        endLine();
        heading = !closing;
        open = !closing;
      case 'ul' || 'ol':
        endLine();
        if (closing) {
          if (lists.isNotEmpty) lists.removeLast();
        } else {
          lists.add(name == 'ul' ? LineKind.bullet : LineKind.numbered);
        }
        kind = lists.isEmpty ? LineKind.paragraph : lists.last;
      case 'li':
        endLine();
        kind = lists.isEmpty ? LineKind.bullet : lists.last;
        open = !closing;
      case 'br':
        open = true;
        endLine();
      case 'strong' || 'b':
        flags = closing ? flags & ~kBoldFlag : flags | kBoldFlag;
      case 'em' || 'i':
        flags = closing ? flags & ~kItalicFlag : flags | kItalicFlag;
      case 'u':
        flags = closing ? flags & ~kUnderlineFlag : flags | kUnderlineFlag;
      case 'a':
        final raw = closing ? null : _hrefPattern.firstMatch(attrs);
        final url = raw == null
            ? null
            : _decode(raw.group(1) ?? raw.group(2) ?? '');
        href = url != null && isSafeLink(url) ? url : null;
    }
  }
  endLine();
  return lines;
}

String _runHtml(RichRun run) {
  var html = _escape(run.text);
  if (run.isUnderlined) html = '<u>$html</u>';
  if (run.isItalic) html = '<em>$html</em>';
  if (run.isBold) html = '<strong>$html</strong>';
  final link = run.href;
  if (link != null && isSafeLink(link)) {
    html =
        '<a href="${_escape(link)}" target="_blank" rel="noopener noreferrer">$html</a>';
  }
  return html;
}

String _lineHtml(RichLine line) =>
    line.isBlank ? '<br>' : line.runs.map(_runHtml).join();

/// The HTML the web's editor understands for [lines]: paragraphs, `<ul>` and
/// `<ol>` groups, with an empty line as `<p><br></p>`.
String linesToHtml(List<RichLine> lines) {
  final out = StringBuffer();
  LineKind? openList;
  void closeList() {
    if (openList != null) {
      out.write(openList == LineKind.bullet ? '</ul>' : '</ol>');
    }
    openList = null;
  }

  for (final line in lines) {
    if (line.kind == LineKind.paragraph) {
      closeList();
      out.write('<p>${_lineHtml(line)}</p>');
      continue;
    }
    if (openList != line.kind) {
      closeList();
      openList = line.kind;
      out.write(line.kind == LineKind.bullet ? '<ul>' : '<ol>');
    }
    out.write('<li>${_lineHtml(line)}</li>');
  }
  closeList();
  return out.toString();
}
