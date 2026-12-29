import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/scout_message_html.dart';

const double _kChipHeight = 42;
const double _kAvatarIndent = 42;

/// Option buttons under Navi's latest Job Scout message. A single-select
/// question sends the tapped option; a multi-select one toggles it (the chosen
/// ones stay filled) and the user sends them with the composer button.
class ScoutOptionButtons extends StatelessWidget {
  const ScoutOptionButtons({
    super.key,
    required this.options,
    required this.isMulti,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final List<ScoutOption> options;
  final bool isMulti;
  final List<String> selected;
  final bool enabled;
  final ValueChanged<ScoutOption> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: _kAvatarIndent),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final option in options)
            _Option(
              option: option,
              picked: isMulti && selected.contains(option.value),
              enabled: enabled,
              onTap: () => onTap(option),
            ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.option,
    required this.picked,
    required this.enabled,
    required this.onTap,
  });

  final ScoutOption option;
  final bool picked;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      selected: picked,
      label: option.label,
      child: Material(
        color: picked ? AppColors.primaryTint : AppColors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: enabled ? AppColors.primary : AppColors.borderStrong,
            width: picked ? 2 : 1.5,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: enabled ? onTap : null,
          child: Container(
            height: _kChipHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            alignment: Alignment.center,
            child: Text(
              option.label,
              style: AppText.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: enabled ? AppColors.primaryDark : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
