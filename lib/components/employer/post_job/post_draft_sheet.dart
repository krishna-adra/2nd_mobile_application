import 'package:flutter/material.dart';

import '../../../models/common/json_read.dart';
import '../../../models/employer/post_job_listing.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../../professional/jobs/job_action_button.dart';
import '../common/employer_sheet.dart';
import 'post_step_header.dart';

/// "Continue your draft?" (board App-Emp-PostDraft): offered when the start
/// page opens and unfinished posts exist. Resolves to the draft to continue,
/// or null to start a new job.
Future<PostJobListing?> showPostDraftSheet(
  BuildContext context,
  List<PostJobListing> drafts,
) {
  return EmployerSheet.show<PostJobListing>(
    context,
    builder: (_) => _DraftSheet(drafts: drafts),
  );
}

class _DraftSheet extends StatefulWidget {
  const _DraftSheet({required this.drafts});

  final List<PostJobListing> drafts;

  @override
  State<_DraftSheet> createState() => _DraftSheetState();
}

class _DraftSheetState extends State<_DraftSheet> {
  late PostJobListing _selected = widget.drafts.first;

  @override
  Widget build(BuildContext context) {
    final count = widget.drafts.length;
    return EmployerSheet(
      title: 'Continue your draft?',
      trailing: const SizedBox.shrink(),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccentButton(
            label: 'Continue draft',
            onPressed: () => Navigator.pop(context, _selected),
          ),
          const SizedBox(height: 10),
          JobActionButton(
            label: 'Start a new job',
            style: JobActionStyle.outline,
            height: 60,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text(
            'You have $count unfinished job ${count == 1 ? 'post' : 'posts'}. Pick one to carry on where you stopped.',
            style: AppText.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final draft in widget.drafts) ...[
            _DraftRow(
              draft: draft,
              isSelected: draft.id == _selected.id,
              onTap: () => setState(() => _selected = draft),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _DraftRow extends StatelessWidget {
  const _DraftRow({
    required this.draft,
    required this.isSelected,
    required this.onTap,
  });

  final PostJobListing draft;
  final bool isSelected;
  final VoidCallback onTap;

  String get _detail {
    final date = shortDate(draft.createdAt);
    return [
      'Step ${draft.resumeStep} of $kPostTotalSteps',
      if (date.isNotEmpty) 'Saved $date',
      if (draft.city.isNotEmpty) draft.city,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      label: '${draft.title}. $_detail',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.controlRadius,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: AppRadius.controlRadius,
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        draft.title,
                        style: AppText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.heading,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _detail,
                        style: AppText.bodySmall.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderStrong,
                      width: isSelected ? 7 : 1.5,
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
