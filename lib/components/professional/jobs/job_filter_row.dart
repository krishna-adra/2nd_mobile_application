import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kFieldHeight = 52;
const double _kLabelGap = 6;
const _kFieldRadius = BorderRadius.all(Radius.circular(8));

/// A filter as a labelled dropdown field: blue label, 52px field with the
/// current value and a chevron; tap opens a picker.
class JobFilterRow extends StatelessWidget {
  const JobFilterRow({
    super.key,
    required this.label,
    required this.value,
    required this.hasValue,
    required this.onTap,
  });

  final String label;
  final String value;

  /// False when [value] is the "Any ..." placeholder (shown faint).
  final bool hasValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: _kLabelGap),
            Material(
              color: AppColors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: _kFieldRadius,
                side: BorderSide(color: AppColors.border),
              ),
              child: InkWell(
                customBorder: const RoundedRectangleBorder(
                  borderRadius: _kFieldRadius,
                ),
                onTap: onTap,
                child: Container(
                  height: _kFieldHeight,
                  padding: const EdgeInsets.only(
                    left: 14,
                    right: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyLarge.copyWith(
                            color: hasValue ? AppColors.ink : AppColors.faint,
                          ),
                        ),
                      ),
                      const Icon(
                        AppIcons.expandMore,
                        size: 22,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
