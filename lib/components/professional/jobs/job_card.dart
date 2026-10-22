import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'job_card_footer.dart';
import 'job_logo_tile.dart';
import 'job_meta_pills.dart';
import 'job_remove_button.dart';
import 'job_save_button.dart';

const int _kOverviewLines = 3;
const double _kSaveOverhang = 8;

/// A job in a list: logo, title, company and place, meta pills, overview.
/// The bookmark shows only when [onSave] is given (web: sponsored jobs only);
/// it is save-only.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    this.onTap,
    this.onSave,
    this.isSaved = false,
    this.onRemove,
    this.isRemoving = false,
  });

  final Job job;
  final VoidCallback? onTap;
  final VoidCallback? onSave;
  final bool isSaved;

  /// Saved tab only: shows Remove instead of the bookmark.
  final VoidCallback? onRemove;
  final bool isRemoving;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      job.companyName,
      job.place,
    ].where((p) => p.isNotEmpty).join(' · ');
    return Semantics(
      container: true,
      label: '${job.title}, $subtitle',
      child: SurfaceCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JobLogoTile(
                  initials: job.initials,
                  imagePath: job.profileImage,
                  seed: job.id,
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: AppText.titleSmall.copyWith(height: 1.35),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: AppText.bodySmall.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onRemove != null)
                  JobRemoveButton(onPressed: onRemove!, isBusy: isRemoving)
                else if (onSave != null)
                  Transform.translate(
                    offset: const Offset(_kSaveOverhang, -_kSaveOverhang),
                    child: JobSaveButton(isSaved: isSaved, onPressed: onSave),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            JobMetaPills(job: job),
            if (job.overview.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                job.overview,
                style: AppText.bodyMedium,
                maxLines: _kOverviewLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.md),
            JobCardFooter(job: job),
          ],
        ),
      ),
    );
  }
}
