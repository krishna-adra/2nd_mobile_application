const int kBoldFlag = 1;
const int kItalicFlag = 2;
const int kUnderlineFlag = 4;

/// How a line of the job description starts.
enum LineKind { paragraph, bullet, numbered }

/// A stretch of text with one set of styles (bit flags of [kBoldFlag],
/// [kItalicFlag], [kUnderlineFlag]) and an optional web link.
class RichRun {
  const RichRun(this.text, {this.flags = 0, this.href});

  final String text;
  final int flags;
  final String? href;

  bool get isBold => flags & kBoldFlag != 0;
  bool get isItalic => flags & kItalicFlag != 0;
  bool get isUnderlined => flags & kUnderlineFlag != 0;
}

/// One line of the job description: a paragraph or a list item. An empty
/// [runs] list is a blank line.
class RichLine {
  const RichLine({this.kind = LineKind.paragraph, this.runs = const []});

  final LineKind kind;
  final List<RichRun> runs;

  String get plain => runs.map((r) => r.text).join();
  bool get isBlank => plain.isEmpty;
}
