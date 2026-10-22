import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import 'pill_chip.dart';

const double _kBarHeight = 44;

/// Horizontally scrolling row of [PillChip]s with one selected.
class PillChipBar extends StatelessWidget {
  const PillChipBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kBarHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (_, i) => PillChip(
          label: labels[i],
          isSelected: i == selectedIndex,
          onTap: () => onSelected(i),
        ),
      ),
    );
  }
}
