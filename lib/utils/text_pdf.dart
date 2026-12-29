import 'dart:convert';
import 'dart:typed_data';

const double _kPageWidth = 595;
const double _kPageHeight = 842;
const double _kMargin = 56;
const double _kFontSize = 11;
const double _kLeading = 15;
const int _kMaxChars = 92;
final RegExp _htmlBreak = RegExp(r'<br\s*/?>', caseSensitive: false);
final RegExp _htmlBlockEnd = RegExp(r'</p>', caseSensitive: false);
final RegExp _htmlTag = RegExp(r'<[^>]+>');

const Map<String, String> _kReplacements = {
  '‘': "'",
  '’': "'",
  '“': '"',
  '”': '"',
  '–': '-',
  '—': '-',
  '…': '...',
  '•': '*',
  ' ': ' ',
};

/// Plain text of a cover letter that may carry `<br/>` / `<p>` markup (the
/// web's editor stores HTML).
String coverLetterPlainText(String input) => input
    .replaceAll(_htmlBreak, '\n')
    .replaceAll(_htmlBlockEnd, '\n')
    .replaceAll(_htmlTag, '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .trim();

/// Word-wraps [text] to lines of at most [maxChars] characters.
List<String> wrapPdfText(String text, {int maxChars = _kMaxChars}) {
  final lines = <String>[];
  for (final paragraph in text.replaceAll('\r', '').split('\n')) {
    if (paragraph.trim().isEmpty) {
      lines.add('');
      continue;
    }
    var line = '';
    for (final word in paragraph.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      if (line.isEmpty) {
        line = word;
      } else if (line.length + 1 + word.length <= maxChars) {
        line = '$line $word';
      } else {
        lines.add(line);
        line = word;
      }
      while (line.length > maxChars) {
        lines.add(line.substring(0, maxChars));
        line = line.substring(maxChars);
      }
    }
    if (line.isNotEmpty) lines.add(line);
  }
  return lines;
}

String _escape(String line) {
  final buffer = StringBuffer();
  for (final rune in line.runes) {
    final ch = String.fromCharCode(rune);
    final mapped = _kReplacements[ch] ?? ch;
    for (final code in mapped.codeUnits) {
      if (code == 0x28 || code == 0x29 || code == 0x5c) {
        buffer.write('\\');
        buffer.writeCharCode(code);
      } else if (code < 0x20 || code > 0xff) {
        buffer.write('?');
      } else {
        buffer.writeCharCode(code);
      }
    }
  }
  return buffer.toString();
}

/// A minimal valid PDF (A4, Helvetica 11 pt, as many pages as the text needs)
/// made from [text]. The web draws the same kind of plain document from the
/// edited cover letter (`text_to_pdf`).
Uint8List textToPdf(String text) {
  final lines = wrapPdfText(coverLetterPlainText(text));
  final perPage = ((_kPageHeight - 2 * _kMargin) / _kLeading).floor();
  final pages = <List<String>>[];
  for (var i = 0; i < lines.length; i += perPage) {
    pages.add(
      lines.sublist(i, i + perPage > lines.length ? lines.length : i + perPage),
    );
  }
  if (pages.isEmpty) pages.add(const ['']);

  // Object numbers: 1 catalog, 2 pages, 3 font, then (page, content) pairs.
  final objects = <int, String>{};
  final kids = <String>[];
  for (var p = 0; p < pages.length; p++) {
    final pageObj = 4 + p * 2;
    final contentObj = pageObj + 1;
    kids.add('$pageObj 0 R');
    final stream = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 $_kFontSize Tf')
      ..writeln('$_kLeading TL')
      ..writeln('$_kMargin ${_kPageHeight - _kMargin} Td');
    for (final line in pages[p]) {
      stream.writeln('(${_escape(line)}) Tj T*');
    }
    stream.writeln('ET');
    final body = stream.toString();
    objects[pageObj] =
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $_kPageWidth $_kPageHeight] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentObj 0 R >>';
    objects[contentObj] =
        '<< /Length ${latin1.encode(body).length} >>\nstream\n$body\nendstream';
  }
  objects[1] = '<< /Type /Catalog /Pages 2 0 R >>';
  objects[2] =
      '<< /Type /Pages /Kids [${kids.join(' ')}] /Count ${pages.length} >>';
  objects[3] = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>';

  final out = BytesBuilder();
  final offsets = <int, int>{};
  void write(String s) => out.add(latin1.encode(s));
  write('%PDF-1.4\n');
  final count = objects.length;
  for (var n = 1; n <= count; n++) {
    offsets[n] = out.length;
    write('$n 0 obj\n${objects[n]}\nendobj\n');
  }
  final xref = out.length;
  write('xref\n0 ${count + 1}\n0000000000 65535 f \n');
  for (var n = 1; n <= count; n++) {
    write('${offsets[n].toString().padLeft(10, '0')} 00000 n \n');
  }
  write(
    'trailer\n<< /Size ${count + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n',
  );
  return out.toBytes();
}
