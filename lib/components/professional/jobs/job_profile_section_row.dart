import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';

const double _kRowHeight = 48;

/// One profile area on the complete-profile sheet, with a "Missing" tag.
class JobProfileSectionRow extends StatelessWidget {
  const JobProfileSectionRow({
    super.key,
    required this.icon,
    required this.label,
    this.hasDivider = true,
  });

  final IconData icon;
  final String label;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kRowHeight,
      decoration: hasDivider
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            )
          : null,
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.muted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(fontSize: 13),
            ),
          ),
          const MetaPill(
            label: 'Missing',
            background: AppColors.errorTint,
            foreground: AppColors.error,
          ),
        ],
      ),
    );
  }
}
