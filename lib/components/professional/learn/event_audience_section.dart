import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import 'event_text_section.dart';

const String _title = 'Who it’s for';
const int _kMaxChipLength = 40;
final RegExp _separator = RegExp(r'[\n;|]');
const List<IconData> _icons = [AppIcons.groups, AppIcons.trendingUp];

/// "Who it's for": short audience entries show as icon pills, longer prose
/// as a paragraph.
class EventAudienceSection extends StatelessWidget {
  const EventAudienceSection({super.key, required this.audience});

  final String audience;

  @override
  Widget build(BuildContext context) {
    final parts = audience
        .split(_separator)
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.any((p) => p.length > _kMaxChipLength)) {
      return EventTextSection(title: _title, body: audience);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(_title, style: AppText.titleMedium.copyWith(height: 1.3)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (var i = 0; i < parts.length; i++)
              MetaPill(
                label: parts[i],
                icon: _icons[i % _icons.length],
                background: AppColors.surface,
                foreground: AppColors.ink,
              ),
          ],
        ),
      ],
    );
  }
}
