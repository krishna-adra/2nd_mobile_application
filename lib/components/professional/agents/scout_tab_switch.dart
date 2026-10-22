import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kSwitchRadius = 14;
const double _kTabRadius = 11;
const double _kTabHeight = 40;
final BoxShadow _kTabShadow = BoxShadow(
  color: AppColors.ink.withValues(alpha: 0.12),
  blurRadius: 3,
  offset: const Offset(0, 1),
);

/// Two-segment Chat / Jobs switch under the Job Scout header.
class ScoutTabSwitch extends StatelessWidget {
  const ScoutTabSwitch({
    super.key,
    required this.jobsSelected,
    required this.jobsLabel,
    required this.onChanged,
  });

  final bool jobsSelected;
  final String jobsLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xxs,
          AppSpacing.gutter,
          AppSpacing.sm,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(_kSwitchRadius),
          ),
          child: Row(
            children: [
              Expanded(
                child: _Segment(
                  label: 'Chat',
                  selected: !jobsSelected,
                  onTap: () => onChanged(false),
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: _Segment(
                  label: jobsLabel,
                  selected: jobsSelected,
                  onTap: () => onChanged(true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: _kTabHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.white : null,
            borderRadius: BorderRadius.circular(_kTabRadius),
            boxShadow: selected ? [_kTabShadow] : null,
          ),
          child: Text(
            label,
            style: AppText.bodyMedium.copyWith(
              fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
              color: selected ? AppColors.ink : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
