import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kSpinner = 24;
const double _kRetryHeight = 44;

/// End of an infinite list: a small spinner while the next page loads, or the
/// error with a Retry button when that page failed. Nothing otherwise.
class PoolListFooter extends StatelessWidget {
  const PoolListFooter({super.key, required this.isLoading, this.error, this.onRetry});

  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error;
    if (message != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center, style: AppText.bodySmall.copyWith(color: AppColors.error)),
            const SizedBox(height: AppSpacing.xs),
            TextButton.icon(
              onPressed: onRetry,
              style: TextButton.styleFrom(minimumSize: const Size(0, _kRetryHeight)),
              icon: const Icon(AppIcons.refresh, size: 20),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (!isLoading) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: SizedBox(
          width: _kSpinner,
          height: _kSpinner,
          child: CircularProgressIndicator(strokeWidth: 2.5, semanticsLabel: 'Loading more profiles'),
        ),
      ),
    );
  }
}
