import 'package:flutter/material.dart';

import '../../../../models/employer/rich_line.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../../utils/job_html_codec.dart';

const double _kIndent = 20;
const double _kLineGap = 6;

/// Shows the job description HTML as styled text: paragraphs, bold, italic,
/// underline, links and bullet or numbered lists. The HTML is parsed into
/// text runs, never rendered as markup.
class JobDescriptionView extends StatelessWidget {
  const JobDescriptionView({super.key, required this.html});

  final String html;

  @override
  Widget build(BuildContext context) {
    final lines = parseJobHtml(html);
    final children = <Widget>[];
    var number = 0;
    for (final line in lines) {
      number = line.kind == LineKind.numbered ? number + 1 : 0;
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: _kLineGap),
          child: _Line(line: line, number: number),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line, required this.number});

  final RichLine line;
  final int number;

  TextStyle get _base =>
      AppText.bodyMedium.copyWith(height: 1.55, color: AppColors.ink);

  TextSpan _span(RichRun run) => TextSpan(
    text: run.text,
    style: _base.copyWith(
      fontWeight: run.isBold ? FontWeight.w800 : null,
      fontStyle: run.isItalic ? FontStyle.italic : null,
      color: run.href == null ? null : AppColors.primaryDark,
      decoration: run.isUnderlined || run.href != null
          ? TextDecoration.underline
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (line.isBlank) return const SizedBox(height: _kLineGap);
    final text = Text.rich(
      TextSpan(
        children: [for (final run in line.runs) _span(run)],
        style: _base,
      ),
    );
    if (line.kind == LineKind.paragraph) return text;
    final marker = line.kind == LineKind.bullet ? '•' : '$number.';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _kIndent,
          child: Text(marker, style: _base),
        ),
        Expanded(child: text),
      ],
    );
  }
}
