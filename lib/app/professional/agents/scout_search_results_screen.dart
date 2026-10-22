import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/professional/agents/scout_header.dart';
import '../../../components/professional/agents/scout_job_actions.dart';
import '../../../components/professional/agents/scout_job_card.dart';
import '../../../components/professional/agents/scout_result_chips.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../models/professional/scout_past_search.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../store/professional/scout_archive_store.dart';
import '../../../utils/scout_download.dart';

/// Stored results of one past search, with a download (copy) action.
class ScoutSearchResultsScreen extends StatefulWidget {
  const ScoutSearchResultsScreen({super.key, required this.search});

  final ScoutPastSearch search;

  @override
  State<ScoutSearchResultsScreen> createState() =>
      _ScoutSearchResultsScreenState();
}

class _ScoutSearchResultsScreenState extends State<ScoutSearchResultsScreen> {
  bool _isDownloading = false;

  /// The search as the latest past-searches call returned it; the route's
  /// copy until a refresh finds it again.
  ScoutPastSearch _current(ScoutArchiveStore store) {
    for (final day in store.days) {
      for (final s in day.searches) {
        if (s.searchId == widget.search.searchId) return s;
      }
    }
    return widget.search;
  }

  /// Pull-to-refresh: there is no single-search endpoint, so the past
  /// searches call runs again and this search is looked up in its answer.
  Future<void> _handleRefresh() => context.read<ScoutArchiveStore>().loadPast();

  Future<void> _handleDownload() async {
    if (_isDownloading) return;
    final archive = context.read<ScoutArchiveStore>();
    final search = _current(archive);
    setState(() => _isDownloading = true);
    final saved = await downloadScoutJobs(
      context,
      jobs: search.results,
      fileName: scoutSearchFileName(search),
    );
    if (saved) await archive.logDownload(search.searchId);
    if (mounted) setState(() => _isDownloading = false);
  }

  @override
  Widget build(BuildContext context) {
    final archive = context.watch<ScoutArchiveStore>();
    final search = _current(archive);
    final jobs = search.results;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          ScoutHeader(
            title: search.title.isEmpty ? 'Search results' : search.title,
            showBeta: false,
          ),
          if (jobs.isEmpty)
            Expanded(
              child: RefreshableState(
                onRefresh: _handleRefresh,
                failure: () => archive.pastError,
                child: const EmptyState(
                  image: AppImages.noData,
                  title: 'No jobs found',
                  message: 'This search had no matches.',
                ),
              ),
            )
          else ...[
            ScoutResultChips(
              bestCount: 0,
              otherCount: 0,
              showFilters: false,
              selectedType: '',
              onSelectType: (_) {},
              onDownload: _handleDownload,
              isDownloading: _isDownloading,
            ),
            Expanded(
              child: AppRefresh(
                onRefresh: _handleRefresh,
                failure: () => archive.pastError,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    14,
                    AppSpacing.gutter,
                    AppSpacing.lg,
                  ),
                  itemCount: jobs.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => ScoutJobCard(
                    job: jobs[i],
                    onView: () => openScoutJob(context, jobs[i]),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
