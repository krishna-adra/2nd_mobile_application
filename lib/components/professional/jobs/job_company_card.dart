import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'job_logo_tile.dart';

/// "About" the company: employer type and description (sponsored jobs), or just
/// the sector for listings from elsewhere.
class JobCompanyCard extends StatelessWidget {
  const JobCompanyCard({super.key, required this.job});

  final Job job;

  static String _about(Job job) =>
      job.isSponsored ? job.companyDescription : job.sector;

  /// False when there is nothing to show, so the body can skip the card.
  static bool hasContent(Job job) =>
      _about(job).isNotEmpty || job.employerType.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final about = _about(job);
    if (!hasContent(job)) return const SizedBox.shrink();
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JobLogoTile(
            initials: job.initials,
            imagePath: job.profileImage,
            seed: job.id,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.isSponsored
                      ? 'About ${job.companyName}'
                      : 'Company sector',
                  style: AppText.titleSmall.copyWith(height: 1.35),
                ),
                if (job.employerType.isNotEmpty && job.isSponsored) ...[
                  const SizedBox(height: 2),
                  Text(job.employerType, style: AppText.bodySmall),
                ],
                if (about.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(about, style: AppText.bodyMedium.copyWith(height: 1.55)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
