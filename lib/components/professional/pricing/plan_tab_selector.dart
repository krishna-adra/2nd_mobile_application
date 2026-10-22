import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kTabHeight = 42;
const double _kTrackPadding = 4;
const double _kTrackRadius = 12;
const double _kTabRadius = 9;
const double _kTabShadowAlpha = 0.12;

/// Segmented control for choosing which plan to look at.
class PlanTabSelector extends StatelessWidget {
  const PlanTabSelector({
    super.key,
    required this.titles,
    required this.selectedIndex,
    required this.onSelected,
    this.currentIndex,
  });

  final List<String> titles;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Tab of the plan the user is on; it gets a green "Current plan" caption.
  final int? currentIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_kTrackPadding),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(_kTrackRadius),
      ),
      child: Row(
        children: [
          for (var i = 0; i < titles.length; i++) ...[
            if (i > 0) const SizedBox(width: _kTrackPadding),
            Expanded(
              child: _Tab(
                title: titles[i],
                isSelected: i == selectedIndex,
                isCurrent: i == currentIndex,
                onTap: () => onSelected(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.title,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: isCurrent ? '$title plan, current plan' : '$title plan',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: _kTabHeight),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.white : null,
            borderRadius: BorderRadius.circular(_kTabRadius),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: _kTabShadowAlpha),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppText.bodyMedium.copyWith(
                  height: 1.2,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                  color: isSelected ? AppColors.ink : AppColors.muted,
                ),
              ),
              if (isCurrent)
                Text(
                  'Current plan',
                  maxLines: 1,
                  style: AppText.bodySmall.copyWith(
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
