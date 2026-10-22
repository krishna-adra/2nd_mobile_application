import 'package:flutter/material.dart';

import '../../../json/professional/jobs_json.dart';
import '../../../store/employer/applicants_store.dart';
import '../../../utils/toast.dart';
import '../../professional/jobs/job_sort_sheet.dart';
import 'applicants_filter_sheet.dart';
import 'role_sheet.dart';
import 'status_category_sheet.dart';

const String _kNoJobMessage = 'No Job Found';

/// Opens the pickers of the Applicants tab (role, status and category,
/// filters, sort) and applies the choice to the [ApplicantsStore].
abstract final class ApplicantsSheets {
  static Future<void> pickRole(
    BuildContext context,
    ApplicantsStore store,
  ) async {
    if (store.jobs.isEmpty) return showToast(context, _kNoJobMessage);
    final job = await RoleSheet.show(
      context,
      jobs: store.jobs,
      selectedId: store.job?.id ?? '',
    );
    if (job != null && job.id != store.job?.id) await store.selectJob(job);
  }

  static Future<void> pickStatusAndCategory(
    BuildContext context,
    ApplicantsStore store,
  ) async {
    final statics = store.statics;
    if (statics == null) return;
    final choice = await StatusCategorySheet.show(
      context,
      statuses: statics.jobStatuses,
      categories: statics.categories,
      initial: (jobStatus: store.jobStatus, category: store.category),
      defaults: (jobStatus: kDefaultJobStatus, category: kAllCategories),
    );
    if (choice == null || !context.mounted) return;
    final hasNoJobs =
        store.jobs.isEmpty &&
        choice.category != kAllCategories &&
        choice.jobStatus == store.jobStatus;
    if (hasNoJobs) return showToast(context, _kNoJobMessage);
    await store.applyStatusAndCategory(
      jobStatus: choice.jobStatus,
      category: choice.category,
    );
  }

  static Future<void> pickFilters(
    BuildContext context,
    ApplicantsStore store,
  ) async {
    final result = await ApplicantsFilterSheet.show(
      context,
      initial: store.filters,
    );
    if (result == null || !context.mounted) return;
    if (result.isEmpty) {
      if (!store.filters.isEmpty) await store.clearFilters();
      return;
    }
    final error = await store.applyFilters(result);
    if (error != null && context.mounted) showToast(context, error);
  }

  static Future<void> pickSort(
    BuildContext context,
    ApplicantsStore store,
  ) async {
    final options = store.statics?.sortOptions;
    if (options == null) return;
    final value = await JobSortSheet.show(
      context,
      options: [for (final o in options) JobSortOption(o.value, o.label)],
      selected: store.sort,
    );
    if (value != null) store.setSort(value);
  }
}
