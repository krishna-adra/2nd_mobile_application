import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kCircle = 96;
const double _kIcon = 44;

/// The document could not be shown: a retry (when [onRetry] is given) and
/// always "Open in browser" as the fallback.
class DocumentViewerError extends StatelessWidget {
  const DocumentViewerError({
    super.key,
    required this.message,
    required this.onOpenExternally,
    this.onRetry,
  });

  final String message;
  final VoidCallback onOpenExternally;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: _kCircle,
                height: _kCircle,
                decoration: const BoxDecoration(color: AppColors.errorTint, shape: BoxShape.circle),
                child: const Icon(AppIcons.pdf, size: _kIcon, color: AppColors.error),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(header: true, child: const Text('Cannot show this document', textAlign: TextAlign.center, style: AppText.titleMedium)),
            const SizedBox(height: AppSpacing.xs),
            Text(message, textAlign: TextAlign.center, style: AppText.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            JobActionButton(label: 'Open in browser', icon: AppIcons.openInNew, onPressed: onOpenExternally),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              JobActionButton(label: 'Try again', icon: AppIcons.refresh, style: JobActionStyle.outline, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
