import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import 'job_logo_tile.dart';

const double _kCardWidth = 220;
const double _kLogoSize = 44;
const double _kApplyHeight = 44;

/// 220px-wide job card for the Home "Latest jobs" strip. [onApply] shows an
/// Apply button; for a job already applied for it reads "Applied" and is off.
class CompactJobCard extends StatelessWidget {
  const CompactJobCard({
    super.key,
    required this.job,
    this.onTap,
    this.onApply,
  });

  final Job job;
  final VoidCallback? onTap;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final canApply = onApply != null && job.isOpen && !job.isApplied;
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
            if (onApply != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _ApplyButton(
                isApplied: job.isApplied,
                onPressed: canApply ? onApply : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.isApplied, required this.onPressed});

  final bool isApplied;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _kApplyHeight,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: AppColors.primaryTint,
          foregroundColor: AppColors.primaryDark,
          disabledForegroundColor: AppColors.muted,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlRadius),
          textStyle: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        child: Text(isApplied ? 'Applied' : 'Apply'),
      ),
    );
  }
}
