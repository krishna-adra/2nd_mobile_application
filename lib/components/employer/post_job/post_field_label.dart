import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

/// Blue 13px field label (the shared [FieldLabel], so the red `*` and muted
/// "(optional)" markers match every other form) with a hint on the right
/// ("Max 600 characters"), as in the form boards.
class PostFieldLabel extends StatelessWidget {
  const PostFieldLabel({
    super.key,
    required this.label,
    this.requirement = FieldRequirement.none,
    this.hint,
  });

  final String label;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;

  /// Right-aligned note.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(child: FieldLabel(label: label, requirement: requirement)),
        if (hint != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              hint!,
              textAlign: TextAlign.end,
              style: AppText.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.subtle,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
