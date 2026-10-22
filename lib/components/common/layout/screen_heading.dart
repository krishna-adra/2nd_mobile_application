import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// Big hero title with a supporting line, used at the top of every auth page.
class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.titleSize,
  });

  final String title;
  final String? subtitle;

  /// Overrides the hero font size (the sign-in board uses 42).
  final double? titleSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: titleSize == null
                ? AppText.hero
                : AppText.hero.copyWith(fontSize: titleSize),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle!,
            style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.5),
          ),
        ],
      ],
    );
  }
}
