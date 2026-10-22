import 'package:flutter/material.dart';

import '../../common/expandable_text.dart';
import 'job_section_card.dart';

const int _kCollapsedLines = 6;

/// "Job description": employer HTML shown as plain text, collapsed with a
/// "Read more" toggle when it overflows.
class JobDescriptionCard extends StatelessWidget {
  const JobDescriptionCard({super.key, required this.html});

  final String html;

  @override
  Widget build(BuildContext context) {
    return JobSectionCard(
      title: 'Job description',
      child: ExpandableText(html, collapsedLines: _kCollapsedLines),
    );
  }
}
