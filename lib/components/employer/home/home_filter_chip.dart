import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 44;

/// A pill that opens a picker and shows the current choice: "Sort Default",
/// "Status Open".
class HomeFilterChip extends StatelessWidget {
  const HomeFilterChip({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    required this.semanticsLabel,
  });

  final String label;

  /// What a screen reader announces before the value: "Sort by", "Status filter".
  final String semanticsLabel;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppText.labelLarge.copyWith(fontWeight: FontWeight.w600);
    return Semantics(
      button: true,
      label: '$semanticsLabel, $value',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.borderStrong),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: _kChipHeight,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Text(label, style: style.copyWith(color: AppColors.muted)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(AppIcons.expandMore, size: 20, color: AppColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
