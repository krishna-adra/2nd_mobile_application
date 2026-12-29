import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

const double _kBlur = 6;
const double _kMinHeight = 150;

/// Wraps a block (resume, cover letter). When [isLocked] it blurs the block
/// behind "Upgrade to view [label]" and an Upgrade button (web
/// `LockedSection`); otherwise it shows [child] as is.
class LockedSection extends StatelessWidget {
  const LockedSection({
    super.key,
    required this.isLocked,
    required this.label,
    required this.onUpgrade,
    required this.child,
  });

  final bool isLocked;

  /// What is locked, e.g. "the resume".
  final String label;
  final VoidCallback onUpgrade;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isLocked) return child;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: _kBlur, sigmaY: _kBlur),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _kMinHeight),
                  child: child,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.white.withValues(alpha: 0.6),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(AppIcons.lock, color: AppColors.muted),
                    const SizedBox(height: 4),
                    Text(
                      'Upgrade to view $label',
                      textAlign: TextAlign.center,
                      style: AppText.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AccentButton(
                      label: 'Upgrade',
                      height: 40,
                      onPressed: onUpgrade,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
