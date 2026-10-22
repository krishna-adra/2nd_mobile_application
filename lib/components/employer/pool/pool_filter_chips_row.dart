import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../professional/jobs/job_filter_chip.dart';

/// The applied filters as removable chips under the search bar (board
/// App-Emp-PoolEmpty). Tapping a chip removes that filter.
class PoolFilterChipsRow extends StatelessWidget {
  const PoolFilterChipsRow({
    super.key,
    required this.labels,
    required this.onRemove,
  });

  final List<String> labels;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (_, i) => JobFilterChip(
          label: labels[i],
          isSelected: true,
          trailingIcon: AppIcons.close,
          semanticHint: 'Removes this filter',
          onTap: () => onRemove(labels[i]),
        ),
      ),
    );
  }
}
