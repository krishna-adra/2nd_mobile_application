import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../public/app_icons.dart';
import '../../../models/professional/scout_job.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../store/professional/scout_store.dart';
import '../../../utils/scout_download.dart';
import '../../../utils/toast.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import 'scout_empty_jobs.dart';
import 'scout_job_actions.dart';
import 'scout_job_card.dart';
import 'scout_result_chips.dart';
import 'scout_searching_view.dart';

const String _kTimeoutMessage =
    'The search took too long. Go to Chat and run it again.';
const String _kNoMatchesMessage =
    'No jobs matched this search. Try describing the role differently in Chat.';
const String _kNoFilteredMessage =
    'I couldn’t find any jobs matching your selected preference, but I found other relevant opportunities based on your search. Take a look at the jobs listed below!';
const String _kEmptyMessage =
    'Tell Navi what you’re looking for in Chat and your matches will appear here.';
const String _kOutOfRunsMessage =
    'You’ve used all your runs for today. Your runs will reset at 12:00 AM.';

/// The "Jobs" tab of Job Scout: empty, searching, or the result list with filters.
class ScoutJobsView extends StatefulWidget {
  const ScoutJobsView({
    super.key,
    required this.onStartChat,
    required this.onPastSearches,
  });

  final VoidCallback onStartChat;
  final VoidCallback onPastSearches;

  @override
  State<ScoutJobsView> createState() => _ScoutJobsViewState();
}

class _ScoutJobsViewState extends State<ScoutJobsView> {
  bool _isDownloading = false;

  VoidCallback get onStartChat => widget.onStartChat;
  VoidCallback get onPastSearches => widget.onPastSearches;

  Future<void> _handleDownload(ScoutStore store) async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    final saved = await downloadScoutJobs(
      context,
      jobs: store.jobs,
      fileName: scoutLiveFileName(store.jobRole, DateTime.now()),
      omit: kScoutLiveOmit,
    );
    if (saved) await store.logDownload();
    if (mounted) setState(() => _isDownloading = false);
  }

  Future<void> _handleSave(
    BuildContext context,
    ScoutStore store,
    ScoutJob job,
  ) async {
    final error = await store.saveJob(job);
    if (error != null && context.mounted) showToast(context, error);
  }

  Widget _card(BuildContext context, ScoutStore store, ScoutJob job) {
    return ScoutJobCard(
      job: job,
      onView: () => openScoutJob(context, job),
      onSave: job.isSecondCareers
          ? null
          : () => _handleSave(context, store, job),
      onThumbUp: job.isSecondCareers
          ? null
          : () => sendScoutThumb(
              context,
              job,
              isUp: true,
              send: store.sendFeedback,
            ),
      onThumbDown: job.isSecondCareers
          ? null
          : () => sendScoutThumb(
              context,
              job,
              isUp: false,
              send: store.sendFeedback,
            ),
      isSaving: store.savingId == job.id,
      isRatingBusy: store.feedbackId == job.id,
    );
  }

  /// Filter flow: selected-filter chips, then "Filtered jobs" and "Other jobs".
  List<Widget> _filteredRows(BuildContext context, ScoutStore store) {
    final filters = store.filters;
    return [
      if (filters.chips.isNotEmpty)
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final chip in filters.chips)
              MetaPill(
                label: chip,
                background: AppColors.primaryTint,
                foreground: AppColors.primaryDark,
              ),
          ],
        ),
      if (filters.filtered.isNotEmpty) ...[
        _SectionTitle('Filtered jobs (${filters.filtered.length})'),
        for (final job in filters.filtered) _card(context, store, job),
      ] else ...[
        const _SectionTitle('Filtered jobs'),
        Text(
          _kNoFilteredMessage,
          textAlign: TextAlign.center,
          style: AppText.bodyMedium.copyWith(color: AppColors.subtle),
        ),
      ],
      if (filters.other.isNotEmpty) ...[
        _SectionTitle('Other jobs (${filters.other.length})'),
        for (final job in filters.other) _card(context, store, job),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutStore>();
    if (store.isSearching && store.displayedCount == 0) {
      return const ScoutSearchingView();
    }
    if (store.displayedCount == 0) {
      return ScoutEmptyJobs(
        icon: store.isOutOfRuns ? AppIcons.hourglass : AppIcons.travelExplore,
        title: _emptyTitle(store),
        message: _emptyMessage(store),
        onStartChat: onStartChat,
        onPastSearches: onPastSearches,
      );
    }
    final rows = store.hasFilterResults
        ? _filteredRows(context, store)
        : [for (final job in store.visibleJobs) _card(context, store, job)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScoutResultChips(
          bestCount: store.countOf(resultTypeBest),
          otherCount: store.countOf(resultTypeOther),
          showFilters: store.hasResultTypes && !store.hasFilterResults,
          selectedType: store.resultType,
          onSelectType: store.selectResultType,
          onDownload: () => _handleDownload(store),
          isDownloading: _isDownloading,
        ),
        if (store.isSearching) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              10,
              AppSpacing.gutter,
              AppSpacing.lg,
            ),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) => rows[i],
          ),
        ),
      ],
    );
  }

  String _emptyTitle(ScoutStore store) {
    if (store.error != null) return 'Something went wrong';
    return store.searchTimedOut ? 'Search timed out' : 'No jobs yet';
  }

  String _emptyMessage(ScoutStore store) {
    final error = store.error;
    if (error != null) return error;
    if (store.isOutOfRuns) return _kOutOfRunsMessage;
    if (store.searchTimedOut) return _kTimeoutMessage;
    if (store.searchCompleted) return _kNoMatchesMessage;
    return _kEmptyMessage;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: AppText.titleSmall));
}
