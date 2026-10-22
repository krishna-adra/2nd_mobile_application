import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/circle_icon_button.dart';

const double _kTopInset = AppSpacing.xs;

/// Top row of a page opened from the Applicants tab: a back button and the
/// page title. An optional [trailing] widget sits at the right.
class ApplicantsPageHeader extends StatelessWidget {
  const ApplicantsPageHeader({
    super.key,
    required this.title,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final Widget? trailing;

  /// False for pages closed with an X in [trailing] instead of a back arrow.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        _kTopInset,
        AppSpacing.gutter,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          if (showBack) ...[
            CircleIconButton.back(context),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.titleLarge,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
