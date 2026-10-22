import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kTitleSize = 24;

/// The 28px page title with a supporting line under the step header.
class PostPageTitle extends StatelessWidget {
  const PostPageTitle({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.lg,
        AppSpacing.gutter,
        AppSpacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppText.displaySmall.copyWith(
                fontSize: _kTitleSize,
                height: 1.1,
                letterSpacing: -0.8,
                color: AppColors.heading,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            Text(
              subtitle!,
              style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
