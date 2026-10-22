import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../agents/navi_avatar.dart';

const int _kStepCount = 3;
const double _kSegmentHeight = 4;
const double _kCloseSize = 44;
const double _kHandleWidth = 40;
const double _kHandleHeight = 4;

/// Top of the registration chat sheet: drag handle, Navi identity, close
/// button and the three progress segments (web: `canvas_navi_dots`).
class EventQuestionsHeader extends StatelessWidget {
  const EventQuestionsHeader({
    super.key,
    required this.activeStep,
    required this.onClose,
  });

  final int activeStep;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: _kHandleWidth,
          height: _kHandleHeight,
          decoration: BoxDecoration(
            color: AppColors.borderStrong,
            borderRadius: BorderRadius.circular(_kHandleHeight),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              const NaviAvatar(),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text('Navi', style: AppText.titleSmall),
                    ),
                    const Text('AI Career Guide', style: AppText.bodySmall),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                tooltip: 'Close',
                constraints: const BoxConstraints(
                  minWidth: _kCloseSize,
                  minHeight: _kCloseSize,
                ),
                icon: const Icon(AppIcons.close, color: AppColors.ink),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Semantics(
            label: 'Step ${activeStep.clamp(1, _kStepCount)} of $_kStepCount',
            child: Row(
              children: [
                for (var i = 1; i <= _kStepCount; i++) ...[
                  if (i > 1) const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Container(
                      height: _kSegmentHeight,
                      decoration: BoxDecoration(
                        color: i <= activeStep
                            ? AppColors.primary
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(_kSegmentHeight),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
      ],
    );
  }
}
