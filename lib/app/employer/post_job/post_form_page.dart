import 'package:flutter/material.dart';

import '../../../components/employer/post_job/post_error_banner.dart';
import '../../../components/employer/post_job/post_footer_bar.dart';
import '../../../components/employer/post_job/post_page_title.dart';
import '../../../components/employer/post_job/post_step_header.dart';
import '../../../stylesheet/app_spacing.dart';

/// The chrome shared by every wizard page: step header, title, an optional
/// error banner, the scrolling [body] and the footer bar.
class PostFormPage extends StatelessWidget {
  const PostFormPage({
    super.key,
    required this.step,
    required this.stepTitle,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    required this.onClose,
    this.subtitle,
    this.onBack,
    this.errorCount = 0,
    this.status,
    this.isLoading = false,
    this.loadingLabel,
    this.scrollController,
    this.totalSteps = kPostTotalSteps,
  });

  final int step;
  final String stepTitle;
  final String title;
  final String? subtitle;
  final Widget body;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback onClose;
  final VoidCallback? onBack;
  final int errorCount;
  final Widget? status;
  final bool isLoading;
  final String? loadingLabel;
  final int totalSteps;

  /// Lets the screen scroll back to the error banner after a failed Next.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PostStepHeader(
          step: step,
          title: stepTitle,
          totalSteps: totalSteps,
          onBack: onBack,
          onClose: onClose,
        ),
        Expanded(
          child: ListView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            children: [
              PostPageTitle(title: title, subtitle: subtitle),
              if (errorCount > 0) PostErrorBanner(count: errorCount),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  0,
                ),
                child: body,
              ),
            ],
          ),
        ),
        PostFooterBar(
          primaryLabel: primaryLabel,
          onPrimary: onPrimary,
          onBack: onBack,
          status: status,
          isLoading: isLoading,
          loadingLabel: loadingLabel,
        ),
      ],
    );
  }
}
