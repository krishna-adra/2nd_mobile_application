import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 36;

/// Backend `job_status` to the word shown on a filter chip.
String postStatusLabel(String status) => switch (status) {
  'opened' => 'Open',
  'paused' => 'Paused',
  'closed' => 'Closed',
  _ => status,
};

/// "All · 3, Open, Paused, Closed" filter chips above the past-jobs list.
class PostStatusFilterRow extends StatelessWidget {
  const PostStatusFilterRow({
    super.key,
    required this.statuses,
    required this.selected,
    required this.totalCount,
    required this.onSelected,
  });

  final List<String> statuses;

  /// The chosen status, or empty for all.
  final String selected;
  final int totalCount;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kChipHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        children: [
          _Chip(
            label: 'All · $totalCount',
            isSelected: selected.isEmpty,
            onTap: () => onSelected(''),
          ),
          for (final s in statuses) ...[
            const SizedBox(width: AppSpacing.xs),
            _Chip(
              label: postStatusLabel(s),
              isSelected: selected == s,
              onTap: () => onSelected(s),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.borderStrong,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: _kChipHeight,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.heading,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
