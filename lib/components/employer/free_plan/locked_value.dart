import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

/// Inline pill for a value hidden on the Free plan (web `LockedValue`): the
/// masked placeholder with a lock. Pass the placeholder, never the real value.
class LockedValue extends StatelessWidget {
  const LockedValue({super.key, required this.masked, this.style});

  final String masked;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Locked. Upgrade your plan to view',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: AppRadius.controlRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                masked,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (style ?? AppText.bodyMedium).copyWith(
                  color: AppColors.muted,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(AppIcons.lock, size: 14, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
