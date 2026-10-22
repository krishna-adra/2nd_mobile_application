import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconSize = 18;
const double _kValueIndent = 26;

/// A labelled value of the organisation details card: a small muted label with
/// an icon, then the value indented under it. [isLast] drops the hairline.
class ProfileDetailRow extends StatelessWidget {
  const ProfileDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: _kIconSize, color: AppColors.muted),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppText.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: _kValueIndent, top: 4),
            child: Text(
              value.isEmpty ? '-' : value,
              style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
