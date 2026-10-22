import 'package:flutter/material.dart';

import '../../../models/professional/scout_job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 36;
const double _kTouchHeight = 44;
const double _kSpinnerSize = 16;

/// One round filter or action chip. [selected] draws the blue outlined look.
class _ResultChip extends StatelessWidget {
  const _ResultChip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;

  /// Shows a spinner instead of the icon and ignores taps.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.primaryDark : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: busy ? null : onTap,
        child: SizedBox(
          height: _kTouchHeight,
          child: Center(
            child: Container(
              height: _kChipHeight,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: ShapeDecoration(
                color: selected ? AppColors.primaryTint : AppColors.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected
                        ? AppColors.primary
                        : AppColors.borderStrong,
                    width: selected ? 1.5 : 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy) ...[
                    const SizedBox(
                      width: _kSpinnerSize,
                      height: _kSpinnerSize,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 6),
                  ] else if (icon != null) ...[
                    ExcludeSemantics(
                      child: Icon(icon, size: 18, color: foreground),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: AppText.labelLarge.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Row under the tab switch: result-type filters plus the copy/download chip.
class ScoutResultChips extends StatelessWidget {
  const ScoutResultChips({
    super.key,
    required this.bestCount,
    required this.otherCount,
    required this.showFilters,
    required this.selectedType,
    required this.onSelectType,
    required this.onDownload,
    this.isDownloading = false,
  });

  final int bestCount;
  final int otherCount;
  final bool showFilters;
  final String selectedType;
  final ValueChanged<String> onSelectType;
  final VoidCallback onDownload;

  /// True while the Excel file is being built; the chip shows a spinner.
  final bool isDownloading;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        10,
        AppSpacing.gutter,
        0,
      ),
      child: Row(
        children: [
          if (showFilters) ...[
            _ResultChip(
              label: 'Best matches · $bestCount',
              selected: selectedType == resultTypeBest,
              onTap: () => onSelectType(resultTypeBest),
            ),
            const SizedBox(width: AppSpacing.xs),
            _ResultChip(
              label: 'Other · $otherCount',
              selected: selectedType == resultTypeOther,
              onTap: () => onSelectType(resultTypeOther),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          _ResultChip(
            label: isDownloading ? 'Preparing…' : 'Download',
            icon: AppIcons.download,
            busy: isDownloading,
            onTap: onDownload,
          ),
        ],
      ),
    );
  }
}
