import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../buttons/accent_button.dart';

/// Illustration + title + message + optional action, for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.image,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.imageHeight = 180,
  });

  /// Asset path from `AppImages`.
  final String image;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            image,
            height: imageHeight,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, textAlign: TextAlign.center, style: AppText.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(message, textAlign: TextAlign.center, style: AppText.bodyMedium),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AccentButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
