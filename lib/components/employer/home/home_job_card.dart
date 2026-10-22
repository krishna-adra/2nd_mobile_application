import 'package:flutter/material.dart';

import '../../../models/employer/home_job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import '../../professional/jobs/job_action_button.dart';
import 'home_stats_row.dart';
import 'home_status_button.dart';
import 'home_status_colors.dart';

const double _kMenuSize = 44;
const double _kCardPadding = 18;
const double _kActionHeight = 48;
const int _kStatusFlex = 5;
const int _kApplicantsFlex = 6;

/// One job post of the Home tab (board App-Emp-Home): who manages it and its
/// status, the title and posting date, the four counts, and the status and
/// "View applicants" controls.
class HomeJobCard extends StatelessWidget {
  const HomeJobCard({
    super.key,
    required this.job,
    required this.onMenu,
    required this.onStatus,
    required this.onViewApplicants,
  });

  final HomeJob job;
  final VoidCallback onMenu;
  final VoidCallback onStatus;
  final VoidCallback onViewApplicants;

  @override
  Widget build(BuildContext context) {
    final colors = homeStatusColors(job.status);
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (job.assignedUserName.isNotEmpty)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MetaPill(
                      label: 'Managed by ${job.assignedUserName}',
                      icon: AppIcons.manageAccounts,
                      background: AppColors.errorTint,
                      foreground: AppColors.actionDark,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              const SizedBox(width: AppSpacing.xs),
              MetaPill(
                label: job.status.label,
                background: colors.background,
                foreground: colors.foreground,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: AppText.titleSmall.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    if (job.postedOn.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          'Posted on ${job.postedOn}',
                          style: AppText.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(10, -8),
                child: IconButton(
                  tooltip: 'Job actions for ${job.title}',
                  onPressed: onMenu,
                  constraints: const BoxConstraints.tightFor(
                    width: _kMenuSize,
                    height: _kMenuSize,
                  ),
                  icon: const Icon(
                    AppIcons.moreVertical,
                    size: 22,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          HomeStatsRow(
            viewed: job.viewCount,
            applied: job.appliedCount,
            notReviewed: job.notReviewedCount,
            shortlisted: job.shortlistedCount,
          ),
          const SizedBox(height: AppSpacing.md),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    flex: _kStatusFlex,
                    child: HomeStatusButton(
                      status: job.status,
                      onTap: onStatus,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: _kApplicantsFlex,
                    child: JobActionButton(
                      label: 'View applicants',
                      height: _kActionHeight,
                      onPressed: onViewApplicants,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
