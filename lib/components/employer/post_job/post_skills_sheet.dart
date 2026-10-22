import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../common/employer_sheet.dart';
import '../../common/fields/bare_input_decoration.dart';

const double _kTopGap = 96;
const double _kSearchHeight = 52;

/// The skills picker (board App-Emp-PostSelect): search, checkboxes, a
/// "Clear all" link and a "Done" button that counts the choice.
class PostSkillsSheet extends StatefulWidget {
  const PostSkillsSheet({
    super.key,
    required this.options,
    required this.initial,
  });

  final List<String> options;
  final List<String> initial;

  /// Opens the sheet; resolves to the chosen skills, or null when dismissed.
  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> options,
    required List<String> initial,
  }) => EmployerSheet.show<List<String>>(
    context,
    topGap: _kTopGap,
    builder: (_) => PostSkillsSheet(options: options, initial: initial),
  );

  @override
  State<PostSkillsSheet> createState() => _PostSkillsSheetState();
}

class _PostSkillsSheetState extends State<PostSkillsSheet> {
  late final Set<String> _chosen = {...widget.initial};
  String _query = '';

  void _toggle(String skill, bool on) =>
      setState(() => on ? _chosen.add(skill) : _chosen.remove(skill));

  void _clear() => setState(_chosen.clear);

  void _done() => Navigator.pop(context, [
    for (final o in widget.options)
      if (_chosen.contains(o)) o,
  ]);

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final o in widget.options)
        if (o.toLowerCase().contains(_query.trim().toLowerCase())) o,
    ];
    final count = _chosen.length;
    return EmployerSheet(
      title: 'Skills',
      isFullHeight: true,
      trailing: TextButton(
        onPressed: count == 0 ? null : _clear,
        child: Text(
          'Clear all',
          style: AppText.labelLarge.copyWith(
            fontSize: 13,
            color: AppColors.primaryDark,
          ),
        ),
      ),
      footer: AccentButton(
        label: count == 0 ? 'Done' : 'Done · $count selected',
        onPressed: _done,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$count selected. Choose all that apply.',
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.subtle,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: _kSearchHeight,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Row(
              children: [
                const Icon(AppIcons.search, color: AppColors.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: AppText.bodyLarge,
                    decoration: bareInputDecoration(
                      hintText: 'Search skills',
                      hintStyle: AppText.bodyLarge.copyWith(
                        color: AppColors.faint,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: visible.isEmpty
                ? const Center(
                    child: Text(
                      'No skills match your search',
                      style: AppText.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (_, i) => _SkillRow(
                      skill: visible[i],
                      isChosen: _chosen.contains(visible[i]),
                      onChanged: (on) => _toggle(visible[i], on),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({
    required this.skill,
    required this.isChosen,
    required this.onChanged,
  });

  final String skill;
  final bool isChosen;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: isChosen,
      onChanged: (on) => onChanged(on ?? false),
      activeColor: AppColors.primary,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      title: Text(
        skill,
        style: AppText.bodyLarge.copyWith(
          fontWeight: isChosen ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
    );
  }
}
