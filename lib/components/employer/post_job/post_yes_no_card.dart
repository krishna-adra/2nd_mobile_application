import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import 'post_error_text.dart';

const double _kOptionHeight = 52;
const double _kQuestionGap = 20;

/// One yes/no question of the Questions step.
class PostYesNoQuestion {
  const PostYesNoQuestion({
    required this.title,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.requirement = FieldRequirement.none,
  });

  final String title;

  /// Required `*` / optional marker after the question.
  final FieldRequirement requirement;
  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;
}

/// A white card with a small caps [heading] and one or more yes/no questions,
/// each shown as two wide option buttons.
class PostYesNoCard extends StatelessWidget {
  const PostYesNoCard({
    super.key,
    required this.heading,
    required this.options,
    required this.questions,
  });

  final String heading;
  final List<String> options;
  final List<PostYesNoQuestion> questions;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading.toUpperCase(), style: AppText.eyebrow),
          for (final q in questions) ...[
            const SizedBox(height: _kQuestionGap),
            FieldLabel(
              label: q.title,
              requirement: q.requirement,
              style: AppText.bodyLarge.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.heading,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _Option(
                      label: options[i],
                      isSelected: q.value == options[i],
                      onTap: () => q.onChanged(options[i]),
                    ),
                  ),
                ],
              ],
            ),
            if (q.errorText != null) PostErrorText(q.errorText!),
          ],
        ],
      ),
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
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.borderStrong,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          onTap: onTap,
          child: SizedBox(
            height: _kOptionHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) ...[
                  const Icon(
                    AppIcons.check,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.heading,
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
