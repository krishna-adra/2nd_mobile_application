import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../tour/tour_keys.dart';
import 'agents_row.dart';
import 'quick_action_tiles.dart';

/// "Start exploring" bento: Jobs (tall blue tile), Learning, Community and
/// the highlighted 2C Agents row. [openRoles] is the count in the Jobs chip.
class QuickActions extends StatelessWidget {
  const QuickActions({
    super.key,
    required this.openRoles,
    required this.onJobs,
    required this.onLearn,
    required this.onCommunity,
    required this.onAgents,
    this.onJobScout,
    this.onResumeBuilder,
  });

  final int openRoles;
  final VoidCallback onJobs;
  final VoidCallback onLearn;
  final VoidCallback onCommunity;
  final VoidCallback onAgents;
  final VoidCallback? onJobScout;
  final VoidCallback? onResumeBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Start exploring',
            style: AppText.titleMedium.copyWith(height: 1.3),
          ),
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: JobsTile(openRoles: openRoles, onTap: onJobs),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SmallTile(
                        icon: AppIcons.coPresent,
                        title: 'Learning',
                        caption: '2C Upskill',
                        body: 'Stay sharp and future-ready.',
                        onTap: onLearn,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: SmallTile(
                        key: TourKeys.community,
                        icon: AppIcons.diversity,
                        title: 'Community',
                        caption: '2C Exchange',
                        body: 'Share the journey.',
                        onTap: onCommunity,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AgentsRow(
          onTap: onAgents,
          onJobScout: onJobScout,
          onResumeBuilder: onResumeBuilder,
        ),
      ],
    );
  }
}
