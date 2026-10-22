import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/circle_icon_button.dart';

const int kPostTotalSteps = 5;
const double _kBarMaxWidth = 160;
const double _kSegmentHeight = 6;
const double _kSegmentGap = 6;
const double _kTopInset = 52;
const double _kButtonSize = 48;

/// Top row of every wizard page (boards App-Emp-PostStep1..4): a back button
/// (hidden on the first page), "Step n of 5 · title" over five progress
/// segments, and a close button that keeps the draft.
class PostStepHeader extends StatelessWidget {
  const PostStepHeader({
    super.key,
    required this.step,
    required this.title,
    required this.onClose,
    this.onBack,
    this.totalSteps = kPostTotalSteps,
  });

  /// 1-based step number.
  final int step;
  final String title;

  /// Edit mode skips the start page, so it counts four steps.
  final int totalSteps;
  final VoidCallback onClose;

  /// Null on the first page, which has no back button.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        top > 0 ? top + AppSpacing.xs : _kTopInset,
        AppSpacing.gutter,
        0,
      ),
      child: Row(
        children: [
          if (onBack == null)
            const SizedBox(width: _kButtonSize, height: _kButtonSize)
          else
            CircleIconButton(
              icon: AppIcons.back,
              label: 'Back',
              onPressed: onBack!,
            ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _Progress(step: step, title: title, totalSteps: totalSteps),
          ),
          const SizedBox(width: AppSpacing.sm),
          CircleIconButton(
            icon: AppIcons.close,
            label: 'Close and keep draft',
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.step,
    required this.title,
    required this.totalSteps,
  });

  final int step;
  final String title;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final label = 'Step $step of $totalSteps';
    return Column(
      children: [
        Text(
          '$label · $title',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.subtle,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: label,
          image: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _kBarMaxWidth),
            child: Row(
              children: [
                for (var i = 1; i <= totalSteps; i++) ...[
                  if (i > 1) const SizedBox(width: _kSegmentGap),
                  Expanded(
                    child: Container(
                      height: _kSegmentHeight,
                      decoration: BoxDecoration(
                        color: i <= step ? AppColors.action : AppColors.border,
                        borderRadius: BorderRadius.circular(
                          _kSegmentHeight / 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
