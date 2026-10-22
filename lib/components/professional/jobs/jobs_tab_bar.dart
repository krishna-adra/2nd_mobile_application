import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const List<String> _labels = ['All jobs', 'Recommended', 'Applied', 'Saved'];
const double _kTabHeight = 44;
const double _kUnderline = 3;

/// Text tabs under the Jobs title: All jobs, Recommended, Applied, Saved.
class JobsTabBar extends StatelessWidget {
  const JobsTabBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kTabHeight + 1,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        itemCount: _labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
        itemBuilder: (_, i) {
          final isSelected = i == selectedIndex;
          return Semantics(
            button: true,
            selected: isSelected,
            label: _labels[i],
            excludeSemantics: true,
            child: InkWell(
              onTap: () => onSelected(i),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        _labels[i],
                        style: AppText.labelLarge.copyWith(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected ? AppColors.ink : AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: _kUnderline,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
