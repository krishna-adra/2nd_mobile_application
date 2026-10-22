import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../models/professional/job_formatting.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import 'job_logo_tile.dart';

const double _kIconButton = 44;
const double _kLogoSize = 60;

/// Orange top of the job detail: back, then logo, title, company and place,
/// and the sponsored and posted-on pills. Save and share live in the bottom bar.
class JobDetailHeader extends StatelessWidget {
  const JobDetailHeader({super.key, required this.job, required this.onBack});

  final Job job;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      job.companyName,
      job.place,
    ].where((p) => p.isNotEmpty).join(' · ');
    return Container(
      color: AppColors.action,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.section,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _HeaderButton(
                    icon: AppIcons.back,
                    label: 'Back',
                    onPressed: onBack,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JobLogoTile(
                      initials: job.initials,
                      imagePath: job.profileImage,
                      seed: job.id,
                      size: _kLogoSize,
                      onDark: true,
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      header: true,
                      child: Text(
                        job.title,
                        style: AppText.titleLarge.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: AppText.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (job.isSponsored)
                          const MetaPill(
                            label: 'Sponsored',
                            icon: AppIcons.verified,
                            background: AppColors.successTint,
                            foreground: AppColors.success,
                          )
                        else
                          const MetaPill(
                            label: 'Non-sponsored',
                            background: AppColors.warningTint,
                            foreground: AppColors.warning,
                          ),
                        if (job.postedOn.isNotEmpty)
                          MetaPill(
                            label: job.postedOn,
                            icon: AppIcons.event,
                            background: AppColors.onActionSoft,
                            foreground: AppColors.white,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: label,
        constraints: const BoxConstraints.tightFor(
          width: _kIconButton,
          height: _kIconButton,
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 22, color: AppColors.white),
      ),
    );
  }
}
