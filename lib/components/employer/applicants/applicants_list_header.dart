import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../professional/jobs/job_search_bar.dart';
import 'applicants_filter_pills.dart';
import 'applicants_role_card.dart';
import 'applicants_segment_tabs.dart';

/// Everything above the applicants list: the role card, status and category
/// pills, the All / Invited / Best fit switch, and the search and filter bar.
class ApplicantsListHeader extends StatelessWidget {
  const ApplicantsListHeader({
    super.key,
    required this.roleTitle,
    required this.roleSubtitle,
    required this.isRoleLoading,
    required this.jobStatus,
    required this.category,
    required this.isCategoryActive,
    required this.isBestFitEnabled,
    required this.search,
    required this.filterCount,
    required this.onRole,
    required this.onStatusAndCategory,
    required this.onSegment,
    required this.onFilter,
  });

  final String roleTitle;
  final String roleSubtitle;
  final bool isRoleLoading;
  final String jobStatus;
  final String category;
  final bool isCategoryActive;
  final bool isBestFitEnabled;
  final TextEditingController search;
  final int filterCount;
  final VoidCallback onRole;
  final VoidCallback onStatusAndCategory;
  final ValueChanged<int> onSegment;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.xxs,
            AppSpacing.gutter,
            0,
          ),
          child: ApplicantsRoleCard(
            title: roleTitle,
            subtitle: roleSubtitle,
            isLoading: isRoleLoading,
            onTap: onRole,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            0,
          ),
          child: ApplicantsFilterPills(
            jobStatus: jobStatus,
            category: category,
            isCategoryActive: isCategoryActive,
            onTap: onStatusAndCategory,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.xs,
            AppSpacing.gutter,
            0,
          ),
          child: ApplicantsSegmentTabs(
            isBestFitEnabled: isBestFitEnabled,
            onSelected: onSegment,
          ),
        ),
        JobSearchBar(
          controller: search,
          hint: 'Search by name',
          onSubmitted: (_) => FocusScope.of(context).unfocus(),
          onClear: search.clear,
          onFilters: onFilter,
          activeFilterCount: filterCount,
        ),
      ],
    );
  }
}
