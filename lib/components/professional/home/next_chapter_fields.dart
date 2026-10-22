import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../models/professional/next_chapter.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/choice_pill.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

/// The four "Your Next Chapter" questions of the profile overlay: job type
/// and work location (multi choice), willing to relocate (single choice) and
/// the optional referral code (web: `professional_manual_signup_four`).
class NextChapterFields extends StatelessWidget {
  const NextChapterFields({
    super.key,
    required this.auth,
    required this.answers,
    required this.errors,
    required this.onChanged,
  });

  final AuthJson auth;
  final NextChapter answers;
  final Map<String, String> errors;
  final ValueChanged<NextChapter> onChanged;

  static List<String> _toggle(List<String> list, String item) =>
      list.contains(item)
      ? [
          for (final i in list)
            if (i != item) i,
        ]
      : [...list, item];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Group(
          label: 'Job Type (Select all that apply)',
          error: errors['job_type'],
          options: [for (final o in auth.jobTypes) o.label],
          isSelected: answers.jobTypes.contains,
          onTap: (v) => onChanged(
            answers.copyWith(jobTypes: _toggle(answers.jobTypes, v)),
          ),
        ),
        _Group(
          label: 'Work Location Preference (Select all that apply)',
          error: errors['location_preference'],
          options: [for (final o in auth.locationPreferences) o.label],
          isSelected: answers.locations.contains,
          onTap: (v) => onChanged(
            answers.copyWith(locations: _toggle(answers.locations, v)),
          ),
        ),
        _Group(
          label: 'Willing to Relocate?',
          error: errors['willing_to_relocate'],
          options: [for (final o in auth.willingToRelocate) o.label],
          isSelected: (v) => answers.willingToRelocate == v,
          onTap: (v) => onChanged(answers.copyWith(willingToRelocate: v)),
        ),
        _Group(
          label: 'Select Your Referral Code',
          requirement: FieldRequirement.optional,
          options: [for (final o in auth.referralCodes) o.label],
          isSelected: (v) => answers.referralCode == v,
          onTap: (v) => onChanged(
            answers.copyWith(referralCode: answers.referralCode == v ? '' : v),
          ),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.label,
    required this.options,
    required this.isSelected,
    required this.onTap,
    this.error,
    this.requirement = FieldRequirement.required,
  });

  final String label;
  final List<String> options;
  final bool Function(String option) isSelected;
  final ValueChanged<String> onTap;
  final String? error;
  final FieldRequirement requirement;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: label, requirement: requirement),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final o in options)
                ChoicePill(
                  label: o,
                  isSelected: isSelected(o),
                  onTap: () => onTap(o),
                ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                error!,
                style: AppText.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}
