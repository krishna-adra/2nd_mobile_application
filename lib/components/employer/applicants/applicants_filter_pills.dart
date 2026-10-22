import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kPillHeight = 36;
const double _kMinTap = 44;

/// The Status and Category pills under the role card. Both open the same
/// sheet; Category is tinted blue while a category other than All is chosen.
class ApplicantsFilterPills extends StatelessWidget {
  const ApplicantsFilterPills({
    super.key,
    required this.jobStatus,
    required this.category,
    required this.isCategoryActive,
    required this.onTap,
  });

  final String jobStatus;
  final String category;
  final bool isCategoryActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        _Pill(name: 'Status', value: jobStatus, isActive: false, onTap: onTap),
        _Pill(
          name: 'Category',
          value: category,
          isActive: isCategoryActive,
          onTap: onTap,
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.name,
    required this.value,
    required this.isActive,
    required this.onTap,
  });

  final String name;
  final String value;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isActive ? AppColors.primaryDark : AppColors.ink;
    return Semantics(
      button: true,
      selected: isActive,
      label: '$name $value',
      hint: 'Opens status and category',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(_kPillHeight / 2),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _kMinTap),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: _kPillHeight,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryTint : AppColors.white,
                borderRadius: BorderRadius.circular(_kPillHeight / 2),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.borderStrong,
                  width: isActive ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    value,
                    style: AppText.labelLarge.copyWith(color: foreground),
                  ),
                  if (!isActive) ...[
                    const SizedBox(width: 6),
                    Icon(AppIcons.expandMore, size: 18, color: foreground),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
