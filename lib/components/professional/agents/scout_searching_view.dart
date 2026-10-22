import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// Shown on the Jobs tab while a search is running.
class ScoutSearchingView extends StatelessWidget {
  const ScoutSearchingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSpacing.md),
          Text('Finding the best matches for you…', style: AppText.titleSmall),
        ],
      ),
    );
  }
}
