import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// One count of a job post: an optional small icon, the number and what it counts.
class HomeStatTile extends StatelessWidget {
  const HomeStatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
  });

  final IconData? icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: AppRadius.controlRadius,
        ),
        child: Column(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: AppColors.muted),
              const SizedBox(height: AppSpacing.xxs),
            ],
            Text(
              '$value',
              style: AppText.titleMedium.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(
                fontSize: 11,
                color: AppColors.subtle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
