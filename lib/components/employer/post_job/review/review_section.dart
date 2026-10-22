import 'package:flutter/material.dart';

import '../../../../public/app_icons.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';

const double _kEditHeight = 44;

/// One block of the review page: a 16px title with an Edit button, then the
/// content. A hairline divider separates it from the next block.
class ReviewSection extends StatelessWidget {
  const ReviewSection({
    super.key,
    required this.title,
    required this.child,
    this.onEdit,
  });

  final String title;
  final Widget child;

  /// Null hides the Edit button (nothing to edit for this block).
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppText.titleSmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.heading,
                  ),
                ),
              ),
            ),
            if (onEdit != null)
              Semantics(
                button: true,
                label: 'Edit $title',
                excludeSemantics: true,
                onTap: onEdit,
                child: InkWell(
                  onTap: onEdit,
                  child: SizedBox(
                    height: _kEditHeight,
                    child: Row(
                      children: [
                        const Icon(
                          AppIcons.edit,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Edit',
                          style: AppText.labelLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        child,
      ],
    );
  }
}
