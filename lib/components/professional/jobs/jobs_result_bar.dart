import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// "190 jobs" on the left, the current sort on the right (tap to change it).
class JobsResultBar extends StatelessWidget {
  const JobsResultBar({
    super.key,
    required this.count,
    required this.sortLabel,
    required this.onSort,
  });

  final int count;
  final String sortLabel;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$count ${count == 1 ? 'job' : 'jobs'}',
          style: AppText.labelLarge.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        TextButton.icon(
          onPressed: onSort,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.subtle,
            minimumSize: const Size(44, 44),
          ),
          icon: const Icon(AppIcons.sort, size: 18),
          label: Text(
            sortLabel,
            style: AppText.labelLarge.copyWith(color: AppColors.subtle),
          ),
        ),
      ],
    );
  }
}
