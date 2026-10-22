import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';

/// Sideways-scrolling row of equal-height cards with the screen gutter as
/// side padding (the Home event and job strips).
class HorizontalStrip extends StatelessWidget {
  const HorizontalStrip({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xxs,
        AppSpacing.gutter,
        AppSpacing.sm,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
