import 'package:flutter/material.dart';

import '../../../models/professional/home_data.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

/// Platform numbers shown instead of jobs while a profile is 30% or less
/// complete (web `render_jobs_carousel`, first branch).
class HomeStatsCard extends StatelessWidget {
  const HomeStatsCard({super.key, required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('2nd Careers', style: AppText.titleSmall),
                    Text('Jobs open now', style: AppText.bodySmall),
                  ],
                ),
              ),
              Text(
                '${data.totalJobs}',
                style: AppText.displaySmall.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Stat(
                  icon: AppIcons.groups,
                  value: data.totalProfessionals,
                  label: 'Professionals in our network',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _Stat(
                  icon: AppIcons.company,
                  value: data.totalEmployers,
                  label: 'Trusted employers onboard',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _Stat(
                  icon: AppIcons.school,
                  value: data.totalLearningPosts,
                  label: 'Partner programs to upskill',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 26, color: AppColors.primary),
        const SizedBox(height: AppSpacing.xxs),
        Text('$value', style: AppText.titleMedium),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.bodySmall.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
