import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kIconBox = 36;

typedef _Fact = ({
  IconData icon,
  Color tint,
  Color color,
  String label,
  String value,
});

/// Two-by-two tiles with the job's workplace, type, schedule and pay.
class JobInfoGrid extends StatelessWidget {
  const JobInfoGrid({super.key, required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final facts = <_Fact>[
      if (job.workplaceType.isNotEmpty)
        (
          icon: AppIcons.location,
          tint: AppColors.successTint,
          color: AppColors.success,
          label: 'Workplace',
          value: job.workplaceType,
        ),
      if (job.jobType.isNotEmpty)
        (
          icon: AppIcons.jobs,
          tint: AppColors.primaryTint,
          color: AppColors.primary,
          label: 'Job type',
          value: job.jobType,
        ),
      if (job.workSchedule.isNotEmpty)
        (
          icon: AppIcons.calendarMonth,
          tint: AppColors.warningTint,
          color: AppColors.warning,
          label: 'Schedule',
          value: job.workSchedule,
        ),
      (
        icon: AppIcons.payments,
        tint: AppColors.errorTint,
        color: AppColors.error,
        label: 'Pay',
        value: job.isPaid ? 'Paid' : 'Volunteer',
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < facts.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Tile(fact: facts[i])),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: i + 1 < facts.length
                      ? _Tile(fact: facts[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.fact});

  final _Fact fact;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _kIconBox,
            height: _kIconBox,
            decoration: BoxDecoration(
              color: fact.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(fact.icon, size: 20, color: fact.color),
          ),
          const SizedBox(height: 10),
          Text(fact.label, style: AppText.bodySmall),
          const SizedBox(height: 2),
          Text(
            fact.value,
            style: AppText.labelLarge.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
