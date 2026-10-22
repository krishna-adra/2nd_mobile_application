import 'package:flutter/material.dart';

import '../../../app/professional/learn/learn_routes.dart';
import '../../../models/professional/learning_post.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/layout/section_header.dart';
import 'learn_actions.dart';
import 'on_demand_card.dart';

const int _kPreviewCount = 3;

/// Recordings preview on the Learn tab, with "See all" to the full list.
class OnDemandSection extends StatelessWidget {
  const OnDemandSection({super.key, required this.recordings});

  final List<LearningPost> recordings;

  void _openAll(BuildContext context) =>
      Navigator.pushNamed(context, LearnRoutes.onDemand);

  @override
  Widget build(BuildContext context) {
    final canExpand = recordings.length > _kPreviewCount;
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'On demand',
            actionLabel: canExpand ? 'See all ${recordings.length}' : null,
            onAction: () => _openAll(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final post in recordings.take(_kPreviewCount)) ...[
            OnDemandCard(post: post, onTap: () => playVideo(context, post)),
            const SizedBox(height: AppSpacing.cardGap),
          ],
        ],
      ),
    );
  }
}
