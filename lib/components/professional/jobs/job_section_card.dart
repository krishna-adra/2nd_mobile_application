import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

/// White card with a section heading, used for the blocks of the job detail.
class JobSectionCard extends StatelessWidget {
  const JobSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.gutter),
  });

  final String title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppText.titleMedium.copyWith(height: 1.3),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
