import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/skeleton/card_list_skeleton.dart';

import '../../../components/professional/agents/chat_input_bar.dart';
import '../../../components/professional/agents/scout_header.dart';
import '../../../components/professional/agents/scout_job_actions.dart';
import '../../../components/professional/agents/scout_job_card.dart';
import '../../../components/professional/agents/scout_confirm_sheet.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../models/professional/scout_job.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../store/professional/scout_archive_store.dart';
import '../../../utils/toast.dart';

/// Jobs the user saved from Job Scout: search, thumbs feedback and remove.
class ScoutSavedScreen extends StatefulWidget {
  const ScoutSavedScreen({super.key});

  @override
  State<ScoutSavedScreen> createState() => _ScoutSavedScreenState();
}

class _ScoutSavedScreenState extends State<ScoutSavedScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ScoutArchiveStore>().loadSaved(search: '');
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _handleSearch() {
    final store = context.read<ScoutArchiveStore>();
    final text = _search.text.trim();
    if (text.isEmpty && store.savedSearch.isEmpty) {
      showToast(context, 'Please enter a search term.');
      return;
    }
    store.loadSaved(search: text);
  }

  Future<void> _handleRemove(ScoutJob job) async {
    final confirmed = await ScoutConfirmSheet.show(
      context,
      sheet: const ScoutConfirmSheet(
        icon: AppIcons.delete,
        iconColor: AppColors.error,
        iconBackground: AppColors.errorTint,
        title: 'Remove saved job?',
        message:
            'Are you sure you want to remove this job from your saved jobs?',
        confirmLabel: 'Remove',
        confirmColor: AppColors.error,
      ),
    );
    if (!confirmed || !mounted) return;
    final error = await context.read<ScoutArchiveStore>().removeSaved(job);
    if (error != null && mounted) showToast(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutArchiveStore>();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const ScoutHeader(title: 'Saved jobs', showBeta: false),
          ColoredBox(
            color: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xxs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: ChatInputBar(
                controller: _search,
                hint: 'Search jobs…',
                onSend: _handleSearch,
                sendColor: AppColors.primary,
                sendIcon: AppIcons.search,
                sendLabel: 'Search',
                isBusy: store.isSavedLoading,
              ),
            ),
          ),
          Expanded(child: _body(store)),
        ],
      ),
    );
  }

  Widget _body(ScoutArchiveStore store) {
    final jobs = store.savedJobs;
    if (jobs.isEmpty) {
      if (store.isSavedLoading) {
        return const CardListSkeleton(label: 'Loading saved jobs');
      }
      final error = store.savedError;
      return RefreshableState(
        onRefresh: store.loadSaved,
        child: error != null
            ? EmptyState(
                image: AppImages.noData,
                title: 'Could not load saved jobs',
                message: error,
                actionLabel: 'Try again',
                onAction: store.loadSaved,
              )
            : const EmptyState(
                image: AppImages.noSavedJobsYet,
                title: 'No saved jobs yet',
                message: 'Save a job from your Job Scout results and it will appear here.',
              ),
      );
    }
    return AppRefresh(
      onRefresh: store.loadSaved,
      failure: () => store.savedError,
      child: _list(store, jobs),
    );
  }

  Widget _list(ScoutArchiveStore store, List<ScoutJob> jobs) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        AppSpacing.lg,
      ),
      itemCount: jobs.length + (store.hasMoreSaved ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        if (i == jobs.length) {
          return Center(
            child: TextButton(
              onPressed: store.isSavedLoading
                  ? null
                  : () => store.loadSaved(more: true),
              child: const Text('Load more'),
            ),
          );
        }
        final job = jobs[i];
        final isPartner = !job.isSecondCareers;
        return ScoutJobCard(
          job: job,
          onView: () => openScoutJob(context, job),
          onRemove: isPartner ? () => _handleRemove(job) : null,
          onThumbUp: isPartner
              ? () => sendScoutThumb(
                  context,
                  job,
                  isUp: true,
                  send: store.sendFeedback,
                )
              : null,
          onThumbDown: isPartner
              ? () => sendScoutThumb(
                  context,
                  job,
                  isUp: false,
                  send: store.sendFeedback,
                )
              : null,
          isSaving: store.removingId == job.id,
          isRatingBusy: store.feedbackId == job.id,
        );
      },
    );
  }
}
