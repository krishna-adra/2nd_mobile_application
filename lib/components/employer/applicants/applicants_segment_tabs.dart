import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const List<String> _kLabels = ['All applicants', 'Invited', 'Best fit'];
const double _kTabHeight = 44;
const double _kPadding = 4;
const int _kBestFitIndex = 2;

/// The All applicants / Invited / Best fit switch. Invited and Best fit open
/// their own pages, so the highlight stays on All applicants.
class ApplicantsSegmentTabs extends StatelessWidget {
  const ApplicantsSegmentTabs({
    super.key,
    required this.onSelected,
    this.isBestFitEnabled = true,
  });

  final ValueChanged<int> onSelected;

  /// Best fit is offered for open jobs only (web: the button is disabled otherwise).
  final bool isBestFitEnabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_kPadding),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Row(
        children: [
          for (var i = 0; i < _kLabels.length; i++)
            Expanded(
              child: _Segment(
                label: _kLabels[i],
                isSelected: i == 0,
                isEnabled: i != _kBestFitIndex || isBestFitEnabled,
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isEnabled
        ? (isSelected ? AppColors.ink : AppColors.subtle)
        : AppColors.faint;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.white : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
          side: isSelected
              ? const BorderSide(color: AppColors.borderStrong)
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
          onTap: isEnabled ? onTap : null,
          child: SizedBox(
            height: _kTabHeight,
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelLarge.copyWith(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
