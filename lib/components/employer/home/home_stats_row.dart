import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import 'home_stat_tile.dart';

/// The four counts of a job post, side by side (web:
/// `employer_home_card_mapping_data`).
class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({
    super.key,
    required this.viewed,
    required this.applied,
    required this.notReviewed,
    required this.shortlisted,
    this.hasIcons = true,
  });

  final int viewed;
  final int applied;
  final int notReviewed;
  final int shortlisted;

  /// The job details page shows the numbers without icons.
  final bool hasIcons;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: HomeStatTile(
              icon: hasIcons ? AppIcons.visibility : null,
              value: viewed,
              label: 'Viewed',
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: HomeStatTile(
              icon: hasIcons ? AppIcons.description : null,
              value: applied,
              label: 'Applied',
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: HomeStatTile(
              icon: hasIcons ? AppIcons.pendingActions : null,
              value: notReviewed,
              label: 'Not reviewed',
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: HomeStatTile(
              icon: hasIcons ? AppIcons.howToReg : null,
              value: shortlisted,
              label: 'Shortlisted',
            ),
          ),
        ],
      ),
    );
  }
}
