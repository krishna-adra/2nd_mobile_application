import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import 'job_action_button.dart';

const double _kGap = 12;
const double _kButtonPadding = 12;

/// Bottom bar of the job detail, in rows of equal-width (50/50) buttons.
/// Web set: Apply, Not interested (Recommended source only), Save (All and
/// Recommended, sponsored jobs) and Share (sponsored jobs). Apply and Not
/// interested share the first row, Save and Share the second; a lone button
/// takes the full width, and a lone Apply with a lone Share pair up.
class JobDetailActions extends StatelessWidget {
  const JobDetailActions({
    super.key,
    required this.job,
    required this.isApplying,
    required this.onApply,
    required this.onNotInterested,
    this.source,
    this.isSaving = false,
    this.onSave,
    this.onShare,
  });

  final Job job;
  final JobsTab? source;
  final bool isApplying;
  final bool isSaving;
  final VoidCallback onApply;
  final VoidCallback onNotInterested;
  final VoidCallback? onSave;
  final VoidCallback? onShare;

  String get _applyLabel {
    if (job.isApplied) return 'Applied';
    if (job.isPaused) return 'Job paused';
    if (job.isClosed) return 'Job closed';
    return 'Apply now';
  }

  Widget _button({
    required Key key,
    required String label,
    required JobActionStyle style,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
  }) => JobActionButton(
    key: key,
    label: label,
    style: style,
    icon: icon,
    isLoading: isLoading,
    horizontalPadding: _kButtonPadding,
    onPressed: onPressed,
  );

  Widget _row(List<Widget> buttons) => Row(
    children: [
      for (var i = 0; i < buttons.length; i++) ...[
        if (i > 0) const SizedBox(width: _kGap),
        Expanded(child: buttons[i]),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final canApply = !job.isApplied && job.isOpen;
    final canDismiss =
        source == JobsTab.recommended && !job.isNotInterested && !job.isApplied;
    final canSave =
        job.isSponsored &&
        (source == null ||
            source == JobsTab.all ||
            source == JobsTab.recommended);
    final first = <Widget>[
      _button(
        key: const Key('job-detail-apply'),
        label: _applyLabel,
        style: job.isApplied ? JobActionStyle.tonal : JobActionStyle.primary,
        icon: job.isApplied ? AppIcons.check : null,
        isLoading: isApplying,
        onPressed: canApply ? onApply : null,
      ),
      if (canDismiss)
        _button(
          key: const Key('job-detail-not-interested'),
          label: 'Not interested',
          style: JobActionStyle.outline,
          icon: AppIcons.thumbDown,
          onPressed: onNotInterested,
        ),
    ];
    final second = <Widget>[
      if (canSave)
        _button(
          key: const Key('job-detail-save'),
          label: job.isSaved ? 'Saved' : 'Save job',
          style: job.isSaved ? JobActionStyle.tonal : JobActionStyle.outline,
          icon: job.isSaved ? AppIcons.bookmark : AppIcons.bookmarkOutline,
          isLoading: isSaving,
          onPressed: job.isSaved || onSave == null ? null : onSave,
        ),
      if (job.isSponsored)
        _button(
          key: const Key('job-detail-share'),
          label: 'Share job',
          style: JobActionStyle.outline,
          icon: AppIcons.share,
          onPressed: onShare,
        ),
    ];
    final rows = first.length == 1 && second.length == 1
        ? [
            _row([...first, ...second]),
          ]
        : [_row(first), if (second.isNotEmpty) _row(second)];
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            14,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const SizedBox(height: _kGap),
                rows[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
