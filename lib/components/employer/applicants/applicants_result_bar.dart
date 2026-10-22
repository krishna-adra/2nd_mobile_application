import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// "Showing 5 of 12 profiles" on the left, the current sort on the right
/// (tap to change it).
class ApplicantsResultBar extends StatelessWidget {
  const ApplicantsResultBar({
    super.key,
    required this.shown,
    required this.total,
    required this.sortLabel,
    required this.onSort,
  });

  final int shown;
  final int total;
  final String sortLabel;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Showing $shown of $total ${total == 1 ? 'profile' : 'profiles'}',
            style: AppText.labelLarge.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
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
