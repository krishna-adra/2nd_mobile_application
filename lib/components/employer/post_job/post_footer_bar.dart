import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../common/employer_footer_buttons.dart';
import '../../common/buttons/accent_button.dart';

const double _kBackWidth = 112;
const double _kBottomInset = 30;

/// The bar pinned under every wizard page: a status line, then Back and the
/// orange primary button (the first page has the primary button only).
class PostFooterBar extends StatelessWidget {
  const PostFooterBar({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.status,
    this.onBack,
    this.isLoading = false,
    this.loadingLabel,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final Widget? status;
  final VoidCallback? onBack;
  final bool isLoading;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.sm,
          AppSpacing.gutter,
          bottom > 0 ? bottom + AppSpacing.xs : _kBottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (status != null) ...[status!, const SizedBox(height: 10)],
            if (onBack == null)
              AccentButton(
                label: primaryLabel,
                onPressed: onPrimary,
                isLoading: isLoading,
                loadingLabel: loadingLabel,
              )
            else
              EmployerFooterButtons(
                primaryLabel: isLoading
                    ? (loadingLabel ?? primaryLabel)
                    : primaryLabel,
                onPrimary: onPrimary,
                secondaryLabel: 'Back',
                onSecondary: onBack,
                isLoading: isLoading,
                secondaryWidth: _kBackWidth,
              ),
          ],
        ),
      ),
    );
  }
}
