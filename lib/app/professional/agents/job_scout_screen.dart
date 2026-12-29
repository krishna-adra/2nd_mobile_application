import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/agents/scout_chat_view.dart';
import '../../../components/professional/agents/scout_composer.dart';
import '../../../components/professional/agents/scout_confirm_sheet.dart';
import '../../../components/professional/agents/scout_header.dart';
import '../../../components/professional/agents/scout_jobs_view.dart';
import '../../../components/professional/agents/scout_tab_switch.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../store/professional/scout_store.dart';
import 'agents_routes.dart';

enum _MenuAction { pastSearches, savedJobs, clear }

/// 2C Job Scout: a Chat tab to describe the role and a Jobs tab with matches.
class JobScoutScreen extends StatefulWidget {
  const JobScoutScreen({super.key});

  @override
  State<JobScoutScreen> createState() => _JobScoutScreenState();
}

class _JobScoutScreenState extends State<JobScoutScreen> {
  bool _showJobs = false;
  late final ScoutStore _store;
  bool _wasSearching = false;

  @override
  void initState() {
    super.initState();
    _store = context.read<ScoutStore>();
    _store.confirmLastRun = _confirmLastRun;
    _store.addListener(_followSearch);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ScoutStore>().start();
    });
  }

  @override
  void dispose() {
    // Leaving Job Scout ends the conversation (web: the page unmounts).
    _store.removeListener(_followSearch);
    _store.confirmLastRun = null;
    _store.reset(notify: false);
    super.dispose();
  }

  /// Opens the Jobs tab whenever a search starts, including one Navi starts
  /// itself after "Confirm & Search".
  void _followSearch() {
    final searching = _store.isSearching;
    if (searching && !_wasSearching && mounted && !_showJobs) {
      setState(() => _showJobs = true);
    }
    _wasSearching = searching;
  }

  /// "One Run Remaining" confirmation (web: `career_copilot_last_run_confirmation`).
  Future<bool> _confirmLastRun() {
    if (!mounted) return Future.value(false);
    return ScoutConfirmSheet.show(
      context,
      sheet: const ScoutConfirmSheet(
        icon: AppIcons.hourglass,
        iconColor: AppColors.warning,
        iconBackground: AppColors.warningTint,
        title: 'One Run Remaining',
        message: 'This is your last run for today. Are you sure you want to proceed?',
        confirmLabel: 'Confirm',
        confirmColor: AppColors.action,
      ),
    );
  }

  Future<void> _handleRunSearch() async {
    final store = context.read<ScoutStore>();
    if (store.isSearching) return;
    await store.runSearch();
  }

  Future<void> _handleClear() async {
    final store = context.read<ScoutStore>();
    final confirmed = await ScoutConfirmSheet.show(
      context,
      sheet: const ScoutConfirmSheet(
        icon: AppIcons.clearSearch,
        iconColor: AppColors.error,
        iconBackground: AppColors.errorTint,
        title: 'Clear this search?',
        message:
            'Your current results will be removed. Past searches stay saved.',
        confirmLabel: 'Clear search',
        confirmColor: AppColors.error,
      ),
    );
    if (!confirmed || !mounted) return;
    setState(() => _showJobs = false);
    await store.clear();
  }

  void _handleMenu(_MenuAction action) {
    switch (action) {
      case _MenuAction.pastSearches:
        Navigator.pushNamed(context, AgentsRoutes.pastSearches);
      case _MenuAction.savedJobs:
        Navigator.pushNamed(context, AgentsRoutes.savedJobs);
      case _MenuAction.clear:
        _handleClear();
    }
  }

  void _showChat() => setState(() => _showJobs = false);

  void _openPastSearches() =>
      Navigator.pushNamed(context, AgentsRoutes.pastSearches);

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutStore>();
    final count = store.jobs.length;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          ScoutHeader(trailing: _OverflowMenu(onSelected: _handleMenu)),
          ScoutTabSwitch(
            jobsSelected: _showJobs,
            jobsLabel: count > 0 ? 'Jobs · $count' : 'Jobs',
            onChanged: (jobs) => setState(() => _showJobs = jobs),
          ),
          Expanded(
            child: _showJobs
                ? ScoutJobsView(
                    onStartChat: _showChat,
                    onPastSearches: _openPastSearches,
                  )
                : ScoutChatView(onRetry: store.retry),
          ),
          if (!_showJobs)
            ScoutComposer(
              onRunSearch: _handleRunSearch,
              onStartNew: _handleClear,
            ),
        ],
      ),
    );
  }
}

class _OverflowMenu extends StatelessWidget {
  const _OverflowMenu({required this.onSelected});

  final ValueChanged<_MenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_MenuAction>(
      tooltip: 'More options',
      icon: const Icon(AppIcons.moreVertical, color: AppColors.ink),
      onSelected: onSelected,
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _MenuAction.pastSearches,
          child: Text('Past searches'),
        ),
        PopupMenuItem(value: _MenuAction.savedJobs, child: Text('Saved jobs')),
        PopupMenuItem(value: _MenuAction.clear, child: Text('Clear search')),
      ],
    );
  }
}
