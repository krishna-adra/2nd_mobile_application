import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'field_frame.dart';
import 'field_requirement.dart';

/// Multi-choice select drawn like [AppTextField]. Tapping opens a bottom sheet
/// of checkboxes; chosen values show as removable chips below.
class MultiSelectField extends StatelessWidget {
  const MultiSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.hint = 'Select',
    this.errorText,
    this.requirement = FieldRequirement.none,
  });

  final String label;
  final List<Option> options;
  final List<Option> selected;
  final ValueChanged<List<Option>> onChanged;
  final String hint;
  final String? errorText;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;

  Future<void> _openPicker(BuildContext context) async {
    final result = await showModalBottomSheet<List<Option>>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _PickerSheet(title: label, options: options, initial: selected),
    );
    if (result != null) onChanged(result);
  }

  void _remove(Option option) =>
      onChanged(selected.where((o) => o.value != option.value).toList());

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    final summary = selected.isEmpty ? hint : '${selected.length} selected';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldFrame(
          label: label,
          requirement: requirement,
          errorText: errorText,
          onTap: () => _openPicker(context),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: selected.isEmpty
                      ? valueStyle.copyWith(color: AppColors.faint)
                      : valueStyle,
                ),
              ),
              const Icon(AppIcons.chevronDown, color: AppColors.muted),
            ],
          ),
        ),
        if (selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final o in selected)
                  InputChip(
                    label: Text(o.label, style: AppText.labelLarge),
                    backgroundColor: AppColors.primaryTint,
                    side: BorderSide.none,
                    deleteIcon: const Icon(AppIcons.close, size: 16),
                    deleteButtonTooltipMessage: 'Remove ${o.label}',
                    onDeleted: () => _remove(o),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.options,
    required this.initial,
  });

  final String title;
  final List<Option> options;
  final List<Option> initial;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  late final Set<int> _chosen = widget.initial.map((o) => o.value).toSet();

  void _toggle(Option option, bool? on) => setState(
    () => on == true ? _chosen.add(option.value) : _chosen.remove(option.value),
  );

  void _done() => Navigator.pop(
    context,
    widget.options.where((o) => _chosen.contains(o.value)).toList(),
  );

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Row(
              children: [
                Expanded(child: Text(widget.title, style: AppText.titleMedium)),
                TextButton(
                  onPressed: _done,
                  child: Text(
                    'Done',
                    style: AppText.labelLarge.copyWith(color: AppColors.action),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              children: [
                for (final o in widget.options)
                  CheckboxListTile(
                    value: _chosen.contains(o.value),
                    onChanged: (on) => _toggle(o, on),
                    title: Text(o.label, style: AppText.bodyLarge),
                    controlAffinity: ListTileControlAffinity.trailing,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
