import 'package:flutter/material.dart';

import '../../../models/professional/scout_past_search.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';

const double _kIconBox = 44;

/// One row of the Past searches list: role and place, date, and match count.
class PastSearchRow extends StatelessWidget {
  const PastSearchRow({
    super.key,
    required this.search,
    required this.date,
    required this.onTap,
  });

  final ScoutPastSearch search;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = search.results.length;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Row(
          children: [
            Container(
              width: _kIconBox,
              height: _kIconBox,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: AppRadius.controlRadius,
              ),
              child: const ExcludeSemantics(
                child: Icon(
                  AppIcons.history,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    search.title.isEmpty ? 'Search' : search.title,
                    style: AppText.bodyLarge.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    date,
                    style: AppText.labelLarge.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            MetaPill(
              label: '$count ${count == 1 ? 'match' : 'matches'}',
              background: AppColors.successTint,
              foreground: AppColors.success,
            ),
          ],
        ),
      ),
    );
  }
}
