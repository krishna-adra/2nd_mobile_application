import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kRingSize = 96;
const double _kChecklistWidth = 280;

/// Full-screen wait while a job is posted or updated (board
/// App-Emp-PostPublishing): a spinning ring, what is happening and a short
/// checklist. Taps are ignored by the page while this shows.
class PostPublishingView extends StatelessWidget {
  const PostPublishingView({
    super.key,
    required this.subtitle,
    required this.isUpdate,
    required this.hasDraft,
  });

  /// "Chief Financial Officer · Northwind Labs".
  final String subtitle;
  final bool isUpdate;

  /// Whether a draft was saved on the way (new posts, not edits).
  final bool hasDraft;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: _kRingSize,
              height: _kRingSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      strokeWidth: 5,
                      color: AppColors.action,
                      backgroundColor: AppColors.border,
                    ),
                  ),
                  Icon(AppIcons.jobs, size: 36, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              liveRegion: true,
              child: Text(
                isUpdate ? 'Updating your job…' : 'Publishing your job…',
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  fontSize: 22,
                  color: AppColors.heading,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '$subtitle\nThis only takes a moment. Please keep the app open.',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: _kChecklistWidth,
              child: Column(
                children: [
                  const _Step(label: 'Details checked', isDone: true),
                  if (hasDraft) const _Step(label: 'Draft saved', isDone: true),
                  _Step(
                    label: isUpdate
                        ? 'Updating the job'
                        : 'Publishing to candidates',
                    isDone: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.isDone});

  final String label;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          if (isDone)
            const Icon(AppIcons.checkCircle, size: 22, color: AppColors.success)
          else
            const SizedBox(
              width: 22,
              height: 22,
              child: Padding(
                padding: EdgeInsets.all(2),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ),
            ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppText.bodyLarge.copyWith(
              fontSize: 13,
              fontWeight: isDone ? FontWeight.w600 : FontWeight.w700,
              color: AppColors.heading,
            ),
          ),
        ],
      ),
    );
  }
}
