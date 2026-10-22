import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_frame.dart';
import 'filter_chip_wrap.dart';

/// A select-style box that shows the chosen values as removable chips and
/// opens a picker when tapped.
class FilterChipsField extends StatelessWidget {
  const FilterChipsField({
    super.key,
    required this.label,
    required this.hint,
    required this.values,
    required this.onTap,
    required this.onRemove,
  });

  final String label;
  final String hint;
  final List<String> values;
  final VoidCallback onTap;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return FieldFrame(
      label: label,
      onTap: onTap,
      semanticsLabel:
          '$label, ${values.isEmpty ? 'none selected' : '${values.length} selected'}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: values.isEmpty
                  ? Text(hint, style: _hintStyle)
                  : FilterChipWrap(values: values, onRemove: onRemove),
            ),
            const Icon(AppIcons.chevronDown, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

final TextStyle _hintStyle = AppText.bodyLarge.copyWith(
  fontWeight: FontWeight.w500,
  color: AppColors.faint,
);
