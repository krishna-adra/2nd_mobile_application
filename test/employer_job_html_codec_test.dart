import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/employer/post_job/editor/link_dialog.dart';
import 'package:second_careers/components/employer/post_job/editor/rich_text_controller.dart';
import 'package:second_careers/models/employer/rich_line.dart';
import 'package:second_careers/utils/job_html_codec.dart';

void main() {
  group('parseJobHtml', () {
    test('reads paragraphs, bold and lists', () {
      final lines = parseJobHtml('<p><strong>The role</strong></p><p>Plain text</p><ul><li>One</li><li>Two</li></ul><ol><li>First</li></ol>');
      expect(lines.map((l) => l.kind), [LineKind.paragraph, LineKind.paragraph, LineKind.bullet, LineKind.bullet, LineKind.numbered]);
      expect(lines.first.runs.single.isBold, isTrue);
      expect(lines[2].plain, 'One');
      expect(lines.last.plain, 'First');
    });

    test('an empty Quill line is one blank line', () {
      final lines = parseJobHtml('<p>a</p><p><br></p><p>b</p>');
      expect(lines.map((l) => l.plain), ['a', '', 'b']);
    });

    test('keeps only safe links and decodes entities', () {
      final lines = parseJobHtml('<p>a &amp; b <a href="https://example.com/x">site</a> <a href="javascript:alert(1)">bad</a></p>');
      final runs = lines.single.runs;
      expect(runs.first.text, 'a & b ');
      expect(runs.firstWhere((r) => r.text == 'site').href, 'https://example.com/x');
      expect(runs.firstWhere((r) => r.text == 'bad').href, isNull);
    });

    test('tags it does not know are dropped and scripts stay text', () {
      final lines = parseJobHtml('<p>Hi <span class="x">there</span></p>');
      expect(lines.single.plain, 'Hi there');
    });
  });

  group('linesToHtml', () {
    test('writes paragraphs, list groups and blank lines', () {
      final html = linesToHtml(const [
        RichLine(runs: [RichRun('The role', flags: kBoldFlag)]),
        RichLine(),
        RichLine(kind: LineKind.bullet, runs: [RichRun('One')]),
        RichLine(kind: LineKind.bullet, runs: [RichRun('Two')]),
        RichLine(runs: [RichRun('A < B')]),
      ]);
      expect(html, '<p><strong>The role</strong></p><p><br></p><ul><li>One</li><li>Two</li></ul><p>A &lt; B</p>');
    });

    test('links carry rel for new tabs and unsafe ones are dropped', () {
      final html = linesToHtml(const [
        RichLine(runs: [RichRun('go', href: 'https://example.com'), RichRun('bad', href: 'javascript:alert(1)')]),
      ]);
      expect(html, contains('<a href="https://example.com" target="_blank" rel="noopener noreferrer">go</a>'));
      expect(html, isNot(contains('javascript')));
    });

    test('round trips through the parser', () {
      const html = '<p><strong>Head</strong></p><ul><li>One <em>two</em></li></ul><ol><li>Three</li></ol>';
      expect(linesToHtml(parseJobHtml(html)), html);
    });
  });

  test('normalizeLink adds https to bare addresses and refuses unsafe ones', () {
    expect(normalizeLink('example.com'), 'https://example.com');
    expect(normalizeLink(' https://example.com/a '), 'https://example.com/a');
    expect(normalizeLink('javascript:alert(1)'), isNull);
    expect(normalizeLink(''), isNull);
  });

  group('RichTextController', () {
    test('loads lines with list prefixes and gives them back', () {
      final controller = RichTextController(lines: parseJobHtml('<p>Intro</p><ul><li>One</li></ul><ol><li>Step</li></ol>'));
      expect(controller.text, 'Intro\n• One\n1. Step');
      final lines = controller.toLines();
      expect(lines.map((l) => l.kind), [LineKind.paragraph, LineKind.bullet, LineKind.numbered]);
      expect(linesToHtml(lines), '<p>Intro</p><ul><li>One</li></ul><ol><li>Step</li></ol>');
      controller.dispose();
    });

    test('bold applies to the selection and survives edits before it', () {
      final controller = RichTextController(lines: const [RichLine(runs: [RichRun('hello world')])]);
      controller.selection = const TextSelection(baseOffset: 6, extentOffset: 11);
      controller.toggle(kBoldFlag);
      expect(linesToHtml(controller.toLines()), '<p>hello <strong>world</strong></p>');
      controller.value = const TextEditingValue(text: 'oh hello world', selection: TextSelection.collapsed(offset: 3));
      expect(linesToHtml(controller.toLines()), '<p>oh hello <strong>world</strong></p>');
      controller.dispose();
    });

    test('text typed after toggling bold is bold', () {
      final controller = RichTextController();
      controller.value = const TextEditingValue(selection: TextSelection.collapsed(offset: 0));
      controller.toggle(kBoldFlag);
      controller.value = const TextEditingValue(text: 'Hi', selection: TextSelection.collapsed(offset: 2));
      expect(linesToHtml(controller.toLines()), '<p><strong>Hi</strong></p>');
      controller.dispose();
    });

    test('the list button turns lines into a list and back', () {
      final controller = RichTextController(lines: const [RichLine(runs: [RichRun('one')]), RichLine(runs: [RichRun('two')])]);
      controller.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
      controller.toggleList(LineKind.bullet);
      expect(controller.text, '• one\n• two');
      controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
      controller.toggleList(LineKind.bullet);
      expect(controller.text, 'one\ntwo');
      controller.dispose();
    });

    test('Enter continues a list and ends it on an empty item', () {
      final controller = RichTextController(lines: const [RichLine(kind: LineKind.bullet, runs: [RichRun('one')])]);
      controller.value = const TextEditingValue(text: '• one\n', selection: TextSelection.collapsed(offset: 6));
      expect(controller.text, '• one\n• ');
      controller.value = const TextEditingValue(text: '• one\n• \n', selection: TextSelection.collapsed(offset: 9));
      expect(controller.text, '• one\n');
      controller.dispose();
    });

    test('a link is stored on the selected text', () {
      final controller = RichTextController(lines: const [RichLine(runs: [RichRun('see site')])]);
      controller.selection = const TextSelection(baseOffset: 4, extentOffset: 8);
      controller.setLink('https://example.com');
      expect(controller.linkAtSelection, 'https://example.com');
      expect(linesToHtml(controller.toLines()), contains('<a href="https://example.com"'));
      controller.dispose();
    });
  });
}
