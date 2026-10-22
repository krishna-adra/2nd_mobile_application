import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/skeleton/row_list_skeleton.dart';

import '../../../components/professional/agents/past_search_row.dart';
import '../../../components/professional/agents/scout_header.dart';
import '../../../components/common/cards/surface_card.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../models/professional/scout_past_search.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../store/professional/scout_archive_store.dart';
import 'agents_routes.dart';

/// Past searches grouped by date; tapping one opens its stored results.
class ScoutPastSearchesScreen extends StatefulWidget {
  const ScoutPastSearchesScreen({super.key});

  @override
  State<ScoutPastSearchesScreen> createState() =>
      _ScoutPastSearchesScreenState();
}

class _ScoutPastSearchesScreenState extends State<ScoutPastSearchesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ScoutArchiveStore>().loadPast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutArchiveStore>();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const ScoutHeader(title: 'Past searches', showBeta: false),
          Expanded(child: _body(context, store)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, ScoutArchiveStore store) {
    final days = store.days;
    if (days.isEmpty) {
      if (store.isPastLoading) {
        return const RowListSkeleton(label: 'Loading past searches');
      }
      final error = store.pastError;
      return RefreshableState(
        onRefresh: store.loadPast,
        child: error != null
            ? EmptyState(
                image: AppImages.noData,
                title: 'Could not load searches',
                message: error,
                actionLabel: 'Try again',
                onAction: store.loadPast,
              )
            : const EmptyState(
                image: AppImages.noData,
                title: 'No past searches',
                message: 'Your earlier searches will show up here.',
              ),
      );
    }
    return AppRefresh(
      onRefresh: store.loadPast,
      failure: () => store.pastError,
      child: _list(store, days),
    );
  }

  Widget _list(ScoutArchiveStore store, List<ScoutPastDay> days) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        AppSpacing.lg,
      ),
      children: [
        for (final day in days) ..._daySection(context, day),
        if (store.hasMorePast)
          Center(
            child: TextButton(
              onPressed: store.isPastLoading
                  ? null
                  : () => store.loadPast(more: true),
              child: store.isPastLoading
                  ? const CircularProgressIndicator()
                  : const Text('Load more'),
            ),
          ),
      ],
    );
  }

  List<Widget> _daySection(BuildContext context, ScoutPastDay day) => [
    Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        day.date.toUpperCase(),
        style: AppText.eyebrow.copyWith(letterSpacing: 1.2),
      ),
    ),
    SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < day.searches.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.border),
            PastSearchRow(
              search: day.searches[i],
              date: day.date,
              onTap: () => Navigator.pushNamed(
                context,
                AgentsRoutes.searchResults,
                arguments: day.searches[i],
              ),
            ),
          ],
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.sm),
  ];
}
