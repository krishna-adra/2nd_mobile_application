import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

final RegExp _permanent = RegExp('permanent', caseSensitive: false);

typedef _Row = ({IconData icon, String label, String value});

/// Icon rows with the secondary facts: time commitment, time zone,
/// specialisation, duration, experience, pay, and every location.
class JobFactsCard extends StatelessWidget {
  const JobFactsCard({super.key, required this.job});

  final Job job;

  List<_Row> get _rows => [
    if (job.timeCommitment.isNotEmpty)
      (
        icon: AppIcons.timer,
        label: 'Time commitment',
        value: job.timeCommitment,
      ),
    if (job.timezone.isNotEmpty)
      (icon: AppIcons.globe, label: 'Time zone', value: job.timezone),
    if (job.specialisation.isNotEmpty)
      (icon: AppIcons.company, label: 'Department', value: job.specialisation),
    if (job.duration.isNotEmpty &&
        !job.duration.contains('Select') &&
        !_permanent.hasMatch(job.jobType))
      (icon: AppIcons.schedule, label: 'Duration', value: job.duration),
    if (job.candidateExperience.isNotEmpty)
      (
        icon: AppIcons.workspace,
        label: 'Candidate experience',
        value: job.candidateExperience,
      ),
    if (job.currency.isNotEmpty && job.annualCompensation.isNotEmpty)
      (
        icon: AppIcons.payments,
        label: 'Annual compensation',
        value: '${job.currency} ${job.annualCompensation}',
      ),
    if (job.locations.isNotEmpty)
      (
        icon: AppIcons.location,
        label: 'Locations',
        value: job.locations.join('\n'),
      ),
    if (job.locations.isEmpty && job.place.isNotEmpty)
      (
        icon: AppIcons.location,
        label: 'Location',
        value: [
          job.place,
          job.state,
          job.country,
        ].where((p) => p.isNotEmpty).join(', '),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    if (rows.isEmpty) return const SizedBox.shrink();
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutter,
        vertical: 6,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(rows[i].icon, size: 22, color: AppColors.muted),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rows[i].label, style: AppText.bodySmall),
                        const SizedBox(height: 2),
                        Text(
                          rows[i].value,
                          style: AppText.labelLarge.copyWith(
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
