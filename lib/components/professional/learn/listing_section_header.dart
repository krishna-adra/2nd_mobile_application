import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconBox = 32;
const double _kIconBoxRadius = 10;
const double _kIconSize = 18;

/// Section title with a tinted icon box and a "N listings" caption.
class ListingSectionHeader extends StatelessWidget {
  const ListingSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.count,
  });

  final String title;
  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: _kIconBox,
          height: _kIconBox,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(_kIconBoxRadius),
          ),
          child: ExcludeSemantics(
            child: Icon(icon, size: _kIconSize, color: AppColors.primary),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppText.titleMedium),
          ),
        ),
        Text(
          count == 1 ? '1 listing' : '$count listings',
          style: AppText.bodySmall,
        ),
      ],
    );
  }
}
