import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/nav/top_bar_row.dart';

/// Top of the Jobs tab: logo with bell and avatar, then the "Jobs" title.
class JobsHeader extends StatelessWidget {
  const JobsHeader({
    super.key,
    required this.notificationCount,
    required this.initials,
    this.imagePath = '',
    required this.onBell,
    required this.onAvatar,
  });

  final int notificationCount;
  final String initials;
  final String imagePath;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TopBarRow(
            initials: initials,
            imagePath: imagePath,
            notificationCount: notificationCount,
            onAvatarTap: onAvatar,
            onBellTap: onBell,
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: const Text('Jobs', style: AppText.titleLarge),
          ),
        ],
      ),
    );
  }
}
