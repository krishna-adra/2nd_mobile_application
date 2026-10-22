import 'package:flutter/material.dart';

import '../../../json/professional/jobs_json.dart';
import '../../../models/professional/job.dart';
import '../../../models/professional/job_formatting.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'job_logo_tile.dart';
import 'job_status_chip.dart';

const int _kProgressSteps = 4;
const double _kSegmentHeight = 6;

/// A job the user applied for: employer's review status and a four-step bar.
/// [status] is the style for the job's `application_status`, if known.
class AppliedJobCard extends StatelessWidget {
  const AppliedJobCard({
    super.key,
    required this.job,
    required this.status,
    this.onTap,
  });

  final Job job;
  final ApplicationStatusStyle? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = status;
    final tone = style?.tone ?? 'primary';
    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    const SizedBox(height: 2),
                    Text(
                      job.companyName,
                      style: AppText.bodySmall.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: JobStatusChip(
                  label: style?.label ?? 'Applied',
                  tone: tone,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(job.appliedOnLabel, style: AppText.bodySmall),
            ],
          ),
          if (job.isClosed) ...[
            const SizedBox(height: AppSpacing.xs),
            const JobStatusChip(
              label: 'This job has been closed',
              tone: 'error',
            ),
          ],
          const SizedBox(height: AppSpacing.sm + 2),
          _ProgressBar(
            filled: style?.steps ?? 0,
            color: jobToneColors(tone).foreground,
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.filled, required this.color});

  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < _kProgressSteps; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xxs),
            Expanded(
              child: Container(
                height: _kSegmentHeight,
                decoration: BoxDecoration(
                  color: i < filled ? color : AppColors.border,
                  borderRadius: BorderRadius.circular(_kSegmentHeight / 2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
