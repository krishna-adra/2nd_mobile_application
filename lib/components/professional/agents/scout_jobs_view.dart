import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../public/app_icons.dart';
import '../../../models/professional/scout_job.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../store/professional/scout_store.dart';
import '../../../utils/scout_download.dart';
import '../../../utils/toast.dart';
import 'scout_empty_jobs.dart';
import 'scout_job_actions.dart';
import 'scout_job_card.dart';
import 'scout_result_chips.dart';
import 'scout_searching_view.dart';

const String _kTimeoutMessage =
    'The search took too long. Go to Chat and run it again.';
const String _kNoMatchesMessage =
    'No jobs matched this search. Try describing the role differently in Chat.';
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
      fileName: kScoutLiveFileName,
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

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutStore>();
    if (store.isSearching) return const ScoutSearchingView();
    if (store.jobs.isEmpty) {
      return ScoutEmptyJobs(
        icon: store.isOutOfRuns ? AppIcons.hourglass : AppIcons.travelExplore,
        title: _emptyTitle(store),
        message: _emptyMessage(store),
        onStartChat: onStartChat,
        onPastSearches: onPastSearches,
      );
    }
    final jobs = store.visibleJobs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScoutResultChips(
          bestCount: store.countOf(resultTypeBest),
          otherCount: store.countOf(resultTypeOther),
          showFilters: store.hasResultTypes,
          selectedType: store.resultType,
          onSelectType: store.selectResultType,
          onDownload: () => _handleDownload(store),
          isDownloading: _isDownloading,
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              10,
              AppSpacing.gutter,
              AppSpacing.lg,
            ),
            itemCount: jobs.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final job = jobs[i];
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
            },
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
