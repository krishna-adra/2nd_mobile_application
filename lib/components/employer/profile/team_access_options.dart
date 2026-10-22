import 'package:flutter/material.dart';

import '../../../json/employer/pool_profile_json.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kRadioSize = 20;

/// "Access type" radio cards of the team form: Admin access and Recruiter
/// access, each with its one-line description. [onChanged] is null when the
/// viewer may not change the access (recruiters).
class TeamAccessOptions extends StatelessWidget {
  const TeamAccessOptions({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final List<EmployerAccess> options;

  /// `employer_sub_admin` or `recruiter`, empty for none.
  final String selected;
  final ValueChanged<EmployerAccess>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(
          label: 'Access type',
          requirement: FieldRequirement.required,
        ),
        const SizedBox(height: 6),
        for (final option in options) ...[
          _Card(
            option: option,
            isSelected: option.apiValue == selected,
            onTap: onChanged == null ? null : () => onChanged!(option),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (errorText != null)
          Text(
            errorText!,
            style: AppText.bodySmall.copyWith(color: AppColors.error),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final EmployerAccess option;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      enabled: onTap != null,
      label: '${option.label}. ${option.description}',
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: _kRadioSize,
                  height: _kRadioSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.muted,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          AppIcons.check,
                          size: 12,
                          color: AppColors.primary,
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.label,
                        style: AppText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        option.description,
                        style: AppText.bodySmall.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
