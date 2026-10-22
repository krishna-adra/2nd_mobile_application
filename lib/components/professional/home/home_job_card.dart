import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import '../jobs/job_logo_tile.dart';
import 'home_button.dart';

const double _kCardWidth = 220;
const double _kLogoSize = 44;
const double _kApplyHeight = 40;
const double _kDisabledOpacity = 0.6;

/// 220px job card of the Home "Latest jobs" strip: logo tile, title, company,
/// meta pills and a tinted Apply button (reads "Applied" and is dimmed when applied).
class HomeJobCard extends StatelessWidget {
  const HomeJobCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onApply,
  });

  final Job job;
  final VoidCallback onTap;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final canApply = job.isOpen && !job.isApplied;
    return SizedBox(
      width: _kCardWidth,
      child: SurfaceCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            JobLogoTile(
              initials: job.initials,
              imagePath: job.profileImage,
              seed: job.id,
              size: _kLogoSize,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              job.title,
              style: AppText.titleSmall.copyWith(height: 1.35),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              job.companyName,
              style: AppText.bodySmall.copyWith(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (job.workplaceType.isNotEmpty)
                  MetaPill(label: job.workplaceType, icon: AppIcons.location),
                MetaPill(label: job.isPaid ? 'Paid' : 'Volunteer'),
              ],
            ),
            const Spacer(),
            const SizedBox(height: AppSpacing.sm),
            IgnorePointer(
              ignoring: !canApply,
              child: Opacity(
                opacity: canApply ? 1 : _kDisabledOpacity,
                child: HomeButton(
                  label: job.isApplied ? 'Applied' : 'Apply',
                  onPressed: onApply,
                  background: AppColors.primaryTint,
                  foreground: AppColors.primaryDark,
                  height: _kApplyHeight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
