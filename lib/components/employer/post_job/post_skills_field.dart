import 'package:flutter/material.dart';

import '../../common/fields/field_requirement.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_frame.dart';
import 'post_removable_chip.dart';
import 'post_skills_sheet.dart';

/// The skills select: a box that opens [PostSkillsSheet], with the chosen
/// skills as removable chips below.
class PostSkillsField extends StatelessWidget {
  const PostSkillsField({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final String? errorText;

  Future<void> _open(BuildContext context) async {
    final result = await PostSkillsSheet.show(
      context,
      options: options,
      initial: selected,
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: selected.isEmpty ? AppColors.faint : AppColors.heading,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldFrame(
          label: 'Skills',
          requirement: FieldRequirement.required,
          errorText: errorText,
          onTap: () => _open(context),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selected.isEmpty
                      ? 'Select skills'
                      : '${selected.length} selected',
                  style: valueStyle,
                ),
              ),
              const Icon(AppIcons.chevronDown, color: AppColors.muted),
            ],
          ),
        ),
        if (selected.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in selected)
                PostRemovableChip(
                  label: s,
                  onRemove: () => onChanged([...selected]..remove(s)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
