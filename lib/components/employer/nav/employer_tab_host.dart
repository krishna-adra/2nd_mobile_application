import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/layout/screen_heading.dart';
import 'employer_top_bar.dart';

/// Body of an employer tab whose screen is not built yet: the standard top bar
/// and the tab's title. Replace the tab's entry in `employer_tabs.dart` with
/// the real screen; the screen renders its own [EmployerTopBar].
class EmployerTabHost extends StatelessWidget {
  const EmployerTabHost({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EmployerTopBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.lg,
              AppSpacing.gutter,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScreenHeading(title: title, titleSize: AppSpacing.xl),
                const SizedBox(height: AppSpacing.xs),
                const Text('This section is coming soon.', style: AppText.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
