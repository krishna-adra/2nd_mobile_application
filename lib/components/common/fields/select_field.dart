import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'field_frame.dart';
import 'field_requirement.dart';

const double _kSheetMaxHeightFraction = 0.7;

/// Single-choice select drawn like [AppTextField] (label above, 52px box).
/// Tapping opens a bottom sheet of options, so the list never covers the
/// neighbouring fields.
class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint = 'Select',
    this.errorText,
    this.requirement = FieldRequirement.none,
  });

  final String label;
  final List<Option> options;
  final Option? value;
  final ValueChanged<Option?> onChanged;
  final String hint;
  final String? errorText;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;

  Future<void> _openPicker(BuildContext context) async {
    final picked = await showModalBottomSheet<Option>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _OptionSheet(title: label, options: options, selected: value),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    return FieldFrame(
      label: label,
      requirement: requirement,
      errorText: errorText,
      onTap: () => _openPicker(context),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value?.label ?? hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: value == null
                  ? valueStyle.copyWith(color: AppColors.faint)
                  : valueStyle,
            ),
          ),
          const Icon(AppIcons.chevronDown, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _OptionSheet extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<Option> options;
  final Option? selected;

  @override
  Widget build(BuildContext context) {
    final maxHeight =
        MediaQuery.sizeOf(context).height * _kSheetMaxHeightFraction;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.xs,
              ),
              child: Text(title, style: AppText.titleMedium),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final o in options)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                      ),
                      title: Text(o.label, style: AppText.bodyLarge),
                      trailing: o.value == selected?.value
                          ? const Icon(AppIcons.check, color: AppColors.action)
                          : null,
                      selected: o.value == selected?.value,
                      onTap: () => Navigator.pop(context, o),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
