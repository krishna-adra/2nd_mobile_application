import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// The title block under the employer top bar on the Home tab (board
/// App-Emp-Home): the organisation name over the "Job posts" title.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.orgName});

  final String orgName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.xs,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (orgName.isNotEmpty)
              Text(
                orgName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodySmall.copyWith(height: 1.3),
              ),
            Semantics(
              header: true,
              child: Text(
                'Job posts',
                style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
