import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_choice_mark.dart';

const double _kRowMinHeight = 44;

/// A checkbox with its sentence (the assign confirmation), with an error line
/// underneath when it is left unticked.
class HomeCheckRow extends StatelessWidget {
  const HomeCheckRow({
    super.key,
    required this.label,
    required this.isChecked,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final bool isChecked;
  final ValueChanged<bool> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          checked: isChecked,
          label: label,
          excludeSemantics: true,
          child: InkWell(
            onTap: () => onChanged(!isChecked),
            child: Container(
              constraints: const BoxConstraints(minHeight: _kRowMinHeight),
              alignment: Alignment.centerLeft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 11),
                    child: JobChoiceMark(isRadio: false, isSelected: isChecked),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        label,
                        style: AppText.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null)
          Text(
            errorText!,
            style: AppText.bodySmall.copyWith(color: AppColors.error),
          ),
      ],
    );
  }
}
