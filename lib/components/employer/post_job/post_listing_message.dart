import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kIconCircle = 72;

/// Empty or error state of a saved list: an icon, a title, one line and an
/// optional button (Try again, Start a new job).
class PostListingMessage extends StatelessWidget {
  const PostListingMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _kIconCircle,
            height: _kIconCircle,
            decoration: const BoxDecoration(
              color: AppColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.titleMedium.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: AppText.bodyMedium),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            JobActionButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
