import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kTileHeight = 52;
const List<String> _kChoices = ['Yes', 'No'];

/// "Are you GST exempt?" as two radio tiles. The chosen tile turns blue.
class CheckoutGstChoice extends StatelessWidget {
  const CheckoutGstChoice({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  /// `Yes`, `No` or empty while unanswered.
  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(
          label: 'Are you GST exempt?',
          requirement: FieldRequirement.required,
        ),
        const SizedBox(height: 6),
        RadioGroup<String>(
          groupValue: value.isEmpty ? null : value,
          onChanged: (choice) => onChanged(choice ?? ''),
          child: Row(
            children: [
              for (final (i, choice) in _kChoices.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _Tile(
                    choice: choice,
                    isSelected: value == choice,
                    onTap: () => onChanged(choice),
                  ),
                ),
              ],
            ],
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

class _Tile extends StatelessWidget {
  const _Tile({
    required this.choice,
    required this.isSelected,
    required this.onTap,
  });

  final String choice;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.field);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      label: choice,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: _kTileHeight,
            child: Row(
              children: [
                const SizedBox(width: 14),
                Radio<String>(value: choice, activeColor: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  choice,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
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
