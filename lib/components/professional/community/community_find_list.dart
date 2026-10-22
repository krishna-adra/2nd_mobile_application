import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

typedef _Highlight = ({IconData icon, String title, String body});

const List<_Highlight> _highlights = [
  (
    icon: AppIcons.community,
    title: 'Discussions',
    body: 'Ask questions and share what you’ve learned.',
  ),
  (
    icon: AppIcons.rolePartner,
    title: 'Introductions',
    body: 'Meet founders and fellow professionals.',
  ),
  (
    icon: AppIcons.event,
    title: 'Community events',
    body: 'Join sessions run by members and partners.',
  ),
];

/// "What you'll find" card: three rows (discussions, introductions, events)
/// split by hairlines.
class CommunityFindList extends StatelessWidget {
  const CommunityFindList({super.key});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < _highlights.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _Row(highlight: _highlights[i]),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.highlight});

  final _Highlight highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ExcludeSemantics(
              child: Icon(highlight.icon, size: 22, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlight.title,
                  style: AppText.titleSmall.copyWith(height: 1.35),
                ),
                const SizedBox(height: 2),
                Text(
                  highlight.body,
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 12,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
