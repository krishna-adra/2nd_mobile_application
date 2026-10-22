import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 42;
const double _kAvatarIndent = 42;

/// Outlined answer buttons under Navi's latest message ("Explore my goals").
class NaviQuickReplies extends StatelessWidget {
  const NaviQuickReplies({
    super.key,
    required this.options,
    required this.onSelected,
    required this.enabled,
    this.isStacked = false,
  });

  final List<String> options;
  final ValueChanged<String> onSelected;
  final bool enabled;

  /// One button per line (employer board) instead of flowing side by side.
  final bool isStacked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: _kAvatarIndent),
      child: Wrap(
        direction: isStacked ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final option in options)
            Semantics(
              button: true,
              enabled: enabled,
              label: option,
              child: Material(
                color: AppColors.white,
                shape: const StadiumBorder(
                  side: BorderSide(color: AppColors.primary, width: 1.5),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: enabled ? () => onSelected(option) : null,
                  child: Container(
                    height: _kChipHeight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      option,
                      style: AppText.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
