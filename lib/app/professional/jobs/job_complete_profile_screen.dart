import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/jobs/job_action_button.dart';
import '../../../components/professional/jobs/job_logo_tile.dart';
import '../../../components/professional/jobs/job_profile_section_row.dart';
import '../../../components/professional/jobs/profile_progress_ring.dart';
import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/app_routes.dart';

const List<({IconData icon, String label})> _sections = [
  (icon: AppIcons.school, label: 'Education'),
  (icon: AppIcons.psychology, label: 'Skills'),
  (icon: AppIcons.filter, label: 'Preferences'),
];

/// Shown instead of applying when the profile is below the required
/// completeness: progress ring, what employers look at, and a way to fix it.
class JobCompleteProfileScreen extends StatelessWidget {
  const JobCompleteProfileScreen({super.key, required this.job});

  final Job job;

  void _completeProfile(BuildContext context) {
    final nav = context.read<NavStore>();
    Navigator.popUntil(
      context,
      (route) => route.isFirst || route.settings.name == AppRoutes.home,
    );
    nav.select(MainTab.profile);
  }

  @override
  Widget build(BuildContext context) {
    final percent =
        job.profilePercentage ??
        context.watch<UserStore>().summary?.profilePercentage ??
        0;
    final subtitle = [
      job.companyName,
      job.place,
    ].where((p) => p.isNotEmpty).join(' · ');
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(AppIcons.back),
        ),
        title: const Text('Job details', style: AppText.titleMedium),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JobLogoTile(
                  initials: job.initials,
                  imagePath: job.profileImage,
                  seed: job.id,
                  size: 60,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(job.title, style: AppText.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  subtitle,
                  style: AppText.bodyMedium.copyWith(height: 1.55),
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.section,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadius.sheetRadius,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: ProfileProgressRing(percent: percent)),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Complete your profile first',
                    textAlign: TextAlign.center,
                    style: AppText.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Employers need a few more details before you can apply for this role.',
                    textAlign: TextAlign.center,
                    style: AppText.bodyMedium.copyWith(
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < _sections.length; i++)
                          JobProfileSectionRow(
                            icon: _sections[i].icon,
                            label: _sections[i].label,
                            hasDivider: i < _sections.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  JobActionButton(
                    label: 'Complete profile',
                    onPressed: () => _completeProfile(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  JobActionButton(
                    label: 'Not now',
                    style: JobActionStyle.outline,
                    onPressed: () => Navigator.pop(context),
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
