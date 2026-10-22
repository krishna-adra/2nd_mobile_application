import 'package:flutter/material.dart';

import '../../../../models/employer/rich_line.dart';
import '../../../../stylesheet/app_colors.dart';

const String _kBulletPrefix = '• ';
const String _kNewline = '\n';
final RegExp _numberedPrefix = RegExp(r'^(\d+)\. ');

/// Text controller of the job-description editor. It keeps bold, italic,
/// underline and link styles per character and writes list items as a
/// "• " or "1. " prefix, so the field is plain text on screen and converts
/// to [RichLine]s for the web's HTML.
class RichTextController extends TextEditingController {
  RichTextController({List<RichLine> lines = const []}) {
    _load(lines);
  }

  List<int> _flags = [];
  List<String?> _links = [];
  int _typing = 0;
  int _lastCaret = 0;
  bool _internal = false;

  /// The content as lines, list prefixes turned into [LineKind]s.
  List<RichLine> toLines() {
    final out = <RichLine>[];
    var start = 0;
    for (final line in text.split(_kNewline)) {
      final (kind, prefix) = _prefixOf(line);
      out.add(
        RichLine(kind: kind, runs: _runs(start + prefix, start + line.length)),
      );
      start += line.length + 1;
    }
    return out.length == 1 && out.first.isBlank ? const [] : out;
  }

  List<RichRun> _runs(int from, int to) {
    final runs = <RichRun>[];
    var i = from;
    while (i < to) {
      var j = i + 1;
      while (j < to && _flags[j] == _flags[i] && _links[j] == _links[i]) {
        j++;
      }
      runs.add(
        RichRun(text.substring(i, j), flags: _flags[i], href: _links[i]),
      );
      i = j;
    }
    return runs;
  }

  (LineKind, int) _prefixOf(String line) {
    if (line.startsWith(_kBulletPrefix)) {
      return (LineKind.bullet, _kBulletPrefix.length);
    }
    final m = _numberedPrefix.firstMatch(line);
    return m == null
        ? (LineKind.paragraph, 0)
        : (LineKind.numbered, m.group(0)!.length);
  }

  void _load(List<RichLine> lines) {
    final buffer = StringBuffer();
    final flags = <int>[];
    final links = <String?>[];
    var number = 0;
    void add(String s, int f, String? l) {
      buffer.write(s);
      flags.addAll(List.filled(s.length, f));
      links.addAll(List<String?>.filled(s.length, l));
    }

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      number = line.kind == LineKind.numbered ? number + 1 : 0;
      if (line.kind == LineKind.bullet) add(_kBulletPrefix, 0, null);
      if (line.kind == LineKind.numbered) add('$number. ', 0, null);
      for (final run in line.runs) {
        add(run.text, run.flags, run.href);
      }
      if (i < lines.length - 1) add(_kNewline, 0, null);
    }
    _flags = flags;
    _links = links;
    _setInternal(
      TextEditingValue(
        text: buffer.toString(),
        selection: TextSelection.collapsed(offset: buffer.length),
      ),
    );
  }

  void _setInternal(TextEditingValue value) {
    _internal = true;
    super.value = value;
    _internal = false;
    _lastCaret = value.selection.start;
  }

  int _flagsBefore(int caret) =>
      caret > 0 && caret <= _flags.length ? _flags[caret - 1] : 0;

  @override
  set value(TextEditingValue newValue) {
    if (_internal) {
      super.value = newValue;
      return;
    }
    final old = text;
    final next = newValue.text;
    var start = 0;
    var inserted = 0;
    if (old != next) {
      final limit = old.length < next.length ? old.length : next.length;
      while (start < limit && old.codeUnitAt(start) == next.codeUnitAt(start)) {
        start++;
      }
      var suffix = 0;
      while (suffix < limit - start &&
          old.codeUnitAt(old.length - 1 - suffix) ==
              next.codeUnitAt(next.length - 1 - suffix)) {
        suffix++;
      }
      inserted = next.length - start - suffix;
      _flags.replaceRange(
        start,
        old.length - suffix,
        List.filled(inserted, _typing),
      );
      _links.replaceRange(
        start,
        old.length - suffix,
        List<String?>.filled(inserted, null),
      );
    } else if (newValue.selection.isCollapsed &&
        newValue.selection.start != _lastCaret) {
      _typing = _flagsBefore(newValue.selection.start);
    }
    _lastCaret = newValue.selection.start;
    super.value = newValue;
    if (inserted == 1 && next[start] == _kNewline) _continueList(start);
  }

  /// After Enter: repeat the list prefix, or end the list on an empty item.
  void _continueList(int newline) {
    final lineStart = newline == 0
        ? 0
        : text.lastIndexOf(_kNewline, newline - 1) + 1;
    final line = text.substring(lineStart, newline);
    final (kind, prefix) = _prefixOf(line);
    if (kind == LineKind.paragraph) return;
    if (line.length == prefix) {
      _replace(lineStart, newline + 1, '', lineStart);
      return;
    }
    final number = kind == LineKind.numbered
        ? int.parse(_numberedPrefix.firstMatch(line)!.group(1)!) + 1
        : 0;
    final next = kind == LineKind.bullet ? _kBulletPrefix : '$number. ';
    _replace(newline + 1, newline + 1, next, newline + 1 + next.length);
  }

  void _replace(int start, int end, String insert, int caret) {
    _flags.replaceRange(start, end, List.filled(insert.length, 0));
    _links.replaceRange(start, end, List<String?>.filled(insert.length, null));
    _typing = 0;
    _setInternal(
      TextEditingValue(
        text: text.replaceRange(start, end, insert),
        selection: TextSelection.collapsed(offset: caret),
      ),
    );
  }

  bool _hasFlag(int from, int to, int flag) {
    var any = false;
    for (var i = from; i < to; i++) {
      if (text[i] == _kNewline) continue;
      any = true;
      if (_flags[i] & flag == 0) return false;
    }
    return any;
  }

  /// Whether [flag] applies at the caret or to the whole selection.
  bool isActive(int flag) {
    final sel = selection;
    if (!sel.isValid) return false;
    return sel.isCollapsed
        ? _typing & flag != 0
        : _hasFlag(sel.start, sel.end, flag);
  }

  /// Toggles bold, italic or underline for the selection, or for what is typed next.
  void toggle(int flag) {
    final sel = selection;
    if (!sel.isValid) return;
    if (sel.isCollapsed) {
      _typing ^= flag;
    } else {
      final on = !_hasFlag(sel.start, sel.end, flag);
      for (var i = sel.start; i < sel.end; i++) {
        _flags[i] = on ? _flags[i] | flag : _flags[i] & ~flag;
      }
    }
    notifyListeners();
  }

  (int, int) _selectionSpan() =>
      selection.isValid ? (selection.start, selection.end) : (0, 0);

  /// Bold on the text of every selected line, the editor's heading.
  void toggleHeading() {
    final (from, to) = _selectionSpan();
    final ranges = <(int, int)>[];
    var allBold = true;
    var offset = 0;
    for (final line in text.split(_kNewline)) {
      final end = offset + line.length;
      if (end >= from && offset <= to) {
        final begin = offset + _prefixOf(line).$2;
        ranges.add((begin, end));
        if (begin < end && !_hasFlag(begin, end, kBoldFlag)) allBold = false;
      }
      offset = end + 1;
    }
    for (final (begin, end) in ranges) {
      for (var i = begin; i < end; i++) {
        _flags[i] = allBold ? _flags[i] & ~kBoldFlag : _flags[i] | kBoldFlag;
      }
    }
    notifyListeners();
  }

  /// Makes the selected lines [kind] items, or plain lines when all already are.
  void toggleList(LineKind kind) {
    final lines = toLines();
    if (lines.isEmpty) return;
    final (from, to) = _selectionSpan();
    final first = _lineIndex(from).clamp(0, lines.length - 1);
    final last = _lineIndex(to).clamp(first, lines.length - 1);
    final allSame = [for (var i = first; i <= last; i++) lines[i].kind == kind]
        .every((same) => same);
    final target = allSame ? LineKind.paragraph : kind;
    _load([
      for (var i = 0; i < lines.length; i++)
        i >= first && i <= last
            ? RichLine(kind: target, runs: lines[i].runs)
            : lines[i],
    ]);
  }

  int _lineIndex(int offset) => _kNewline
      .allMatches(text.substring(0, offset.clamp(0, text.length)))
      .length;

  /// Link of the first selected character, or null.
  String? get linkAtSelection {
    final sel = selection;
    return sel.isValid && !sel.isCollapsed && sel.start < _links.length
        ? _links[sel.start]
        : null;
  }

  bool get hasRangeSelection => selection.isValid && !selection.isCollapsed;

  /// Links the selected text to [href], or removes the link when null.
  void setLink(String? href) {
    final sel = selection;
    if (!sel.isValid || sel.isCollapsed) return;
    for (var i = sel.start; i < sel.end; i++) {
      if (text[i] != _kNewline) _links[i] = href;
    }
    notifyListeners();
  }

  TextStyle _styleOf(int flags, String? link) => TextStyle(
    fontWeight: flags & kBoldFlag != 0 ? FontWeight.w800 : null,
    fontStyle: flags & kItalicFlag != 0 ? FontStyle.italic : null,
    color: link == null ? null : AppColors.primaryDark,
    decoration: flags & kUnderlineFlag != 0 || link != null
        ? TextDecoration.underline
        : null,
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (_flags.length != text.length) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final children = <InlineSpan>[];
    var i = 0;
    while (i < text.length) {
      var j = i + 1;
      while (j < text.length &&
          _flags[j] == _flags[i] &&
          _links[j] == _links[i]) {
        j++;
      }
      children.add(
        TextSpan(
          text: text.substring(i, j),
          style: _styleOf(_flags[i], _links[i]),
        ),
      );
      i = j;
    }
    return TextSpan(style: style, children: children);
  }
}
