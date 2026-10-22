import 'package:flutter/material.dart';

import '../../../models/employer/interview_message.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_choice_mark.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kCardHeight = 96;
const double _kGap = 10;
const Map<InviteSchedule, String> _kLabels = {
  InviteSchedule.link:
      'Please use the following link to book a convenient time with me',
  InviteSchedule.availability: "I don't have a link with my availability",
};

/// The two ways to schedule an interview, as side-by-side radio cards: a
/// booking link, or availability listed in the message.
class InviteScheduleChoice extends StatelessWidget {
  const InviteScheduleChoice({
    super.key,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final InviteSchedule? selected;
  final ValueChanged<InviteSchedule> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(
          label: 'Schedule options',
          requirement: FieldRequirement.required,
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          container: true,
          label: 'Schedule options',
          // IntrinsicHeight: the form scrolls, so the row's height is unbounded and `stretch` alone cannot lay out.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final option in InviteSchedule.values) ...[
                  if (option != InviteSchedule.values.first)
                    const SizedBox(width: _kGap),
                  Expanded(
                    child: _Option(
                      label: _kLabels[option]!,
                      isSelected: option == selected,
                      onTap: () => onChanged(option),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              errorText!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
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
      checked: isSelected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.borderStrong,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _kCardHeight),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JobChoiceMark(isRadio: true, isSelected: isSelected),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: AppText.labelLarge.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        height: 1.4,
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.ink,
                      ),
                    ),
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
