import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/layout/no_data_view.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kButtonHeight = 60;

/// "No Data Found" for an applicants list: illustration, a message saying
/// why, a primary action when the list is narrowed ([narrowLabel]) and a
/// shortcut to the Pool.
class ApplicantsEmptyView extends StatelessWidget {
  const ApplicantsEmptyView({
    super.key,
    required this.message,
    required this.onBrowsePool,
    this.narrowLabel,
    this.onNarrow,
    this.isScrollable = false,
  });

  final String message;
  final VoidCallback onBrowsePool;

  /// Label of the action that undoes the narrowing, e.g. "Show all categories".
  final String? narrowLabel;
  final VoidCallback? onNarrow;

  /// True when the view fills a bounded space on its own (see [NoDataView]).
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final hasNarrow = narrowLabel != null && onNarrow != null;
    return NoDataView(
      message: message,
      isScrollable: isScrollable,
      children: [
        const SizedBox(height: AppSpacing.lg - 2),
        if (hasNarrow) ...[
          AccentButton(label: narrowLabel!, onPressed: onNarrow),
          const SizedBox(height: AppSpacing.sm - 2),
          JobActionButton(
            label: 'Browse the Pool',
            style: JobActionStyle.outline,
            height: _kButtonHeight,
            onPressed: onBrowsePool,
          ),
        ] else
          AccentButton(label: 'Browse the Pool', onPressed: onBrowsePool),
      ],
    );
  }
}
