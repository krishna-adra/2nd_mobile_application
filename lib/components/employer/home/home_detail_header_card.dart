import 'package:flutter/material.dart';

import '../../../models/employer/home_job.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import 'home_stats_row.dart';
import 'home_status_colors.dart';

const double _kLogoSize = 48;

/// Top card of the job details page: the organisation tile, the job title,
/// its status, who manages it, and the four counts.
class HomeDetailHeaderCard extends StatelessWidget {
  const HomeDetailHeaderCard({
    super.key,
    required this.job,
    required this.orgName,
    required this.orgInitials,
  });

  final HomeJob job;
  final String orgName;
  final String orgInitials;

  String get _meta => [
    if (job.postedOn.isNotEmpty) 'Posted on ${job.postedOn}',
    if (job.assignedUserName.isNotEmpty) 'Managed by ${job.assignedUserName}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final colors = homeStatusColors(job.status);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: _kLogoSize,
                height: _kLogoSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: AppRadius.controlRadius,
                ),
                child: Text(
                  orgInitials,
                  style: AppText.titleSmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        job.title,
                        style: AppText.titleMedium.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (orgName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          orgName,
                          style: AppText.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              MetaPill(
                label: job.status.label,
                background: colors.background,
                foreground: colors.foreground,
              ),
            ],
          ),
          if (_meta.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              _meta,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          HomeStatsRow(
            hasIcons: false,
            viewed: job.viewCount,
            applied: job.appliedCount,
            notReviewed: job.notReviewedCount,
            shortlisted: job.shortlistedCount,
          ),
        ],
      ),
    );
  }
}
