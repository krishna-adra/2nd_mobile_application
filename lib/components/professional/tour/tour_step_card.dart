import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kMaxWidth = 340;
const double _kButtonHeight = 44;
const double _kButtonWidth = 88;
const double _kDotSize = 8;

/// The card shown next to a highlighted target, laid out like the web's
/// tourguidejs dialog: centred title, italic text, then Back, the step dots
/// with "1/5" and Next (Finish on the last step). Back is hidden on the first
/// step; "Skip" sits under the buttons until the last step.
class TourStepCard extends StatelessWidget {
  const TourStepCard({
    super.key,
    required this.title,
    required this.content,
    required this.index,
    required this.total,
    required this.onNext,
    required this.onPrevious,
    required this.onSkip,
  });

  final String title;
  final String content;
  final int index;
  final int total;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onSkip;

  bool get _isFirst => index == 0;
  bool get _isLast => index == total - 1;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _kMaxWidth),
      child: Semantics(
        container: true,
        label: 'Tour step ${index + 1} of $total',
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadius.cardRadius,
            boxShadow: AppShadows.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title.isNotEmpty) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppText.titleMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(
                  content,
                  style: AppText.bodyMedium.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    SizedBox(
                      width: _kButtonWidth,
                      child: _isFirst
                          ? null
                          : _CardButton(label: 'Back', onPressed: onPrevious),
                    ),
                    Expanded(
                      child: _Progress(index: index, total: total),
                    ),
                    SizedBox(
                      width: _kButtonWidth,
                      child: _CardButton(
                        label: _isLast ? 'Finish' : 'Next',
                        onPressed: onNext,
                        isPrimary: true,
                      ),
                    ),
                  ],
                ),
                if (!_isLast)
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(_kButtonHeight, _kButtonHeight),
                    ),
                    onPressed: onSkip,
                    child: Text(
                      'Skip',
                      style: AppText.labelLarge.copyWith(
                        color: AppColors.subtle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Step dots and the "1/5" counter.
class _Progress extends StatelessWidget {
  const _Progress({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xxs,
            children: [
              for (var i = 0; i < total; i++)
                SizedBox(
                  width: _kDotSize,
                  height: _kDotSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == index
                          ? AppColors.primary
                          : AppColors.borderStrong,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text('${index + 1}/$total', style: AppText.bodySmall),
        ],
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: AppRadius.controlRadius);
    const size = Size(_kButtonWidth, _kButtonHeight);
    if (!isPrimary) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          shape: shape,
          side: const BorderSide(color: AppColors.borderStrong),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: AppText.labelLarge.copyWith(color: AppColors.subtle),
        ),
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.action,
        foregroundColor: AppColors.white,
        minimumSize: size,
        shape: shape,
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: AppText.labelLarge.copyWith(color: AppColors.white),
      ),
    );
  }
}
