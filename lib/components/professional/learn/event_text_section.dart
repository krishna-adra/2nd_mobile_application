import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/expandable_text.dart';

const int _kCollapsedLines = 5;

/// Heading and a paragraph ("About this session").
class EventTextSection extends StatelessWidget {
  const EventTextSection({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: AppText.titleMedium.copyWith(height: 1.3)),
        ),
        const SizedBox(height: AppSpacing.xs),
        ExpandableText(body, collapsedLines: _kCollapsedLines),
      ],
    );
  }
}
