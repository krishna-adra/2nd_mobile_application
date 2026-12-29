import 'package:flutter/material.dart';

import '../../../models/professional/home_data.dart';
import '../../../models/professional/job.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/skeleton/home_strips_skeleton.dart';
import '../../common/skeleton/profile_card_skeleton.dart';
import 'founders_banner.dart';
import 'home_events_strip.dart';
import 'home_hero.dart';
import 'home_jobs_strip.dart';
import 'home_stats_card.dart';
import 'moonlighting_note.dart';
import 'profile_completion_card.dart';
import 'quick_actions.dart';

/// Web: at or below this the home page shows platform numbers instead of jobs.
const int kHomeStatsMaxPercent = 30;
const double _kBottomClearance = AppSpacing.md;

/// Scrolling body of Home, top to bottom: greeting and profile card, events,
/// jobs, "Start exploring", founders' message and the moonlighting note.
/// [data] is null while loading (a skeleton stands in for events and jobs).
class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.header,
    required this.data,
    required this.percent,
    required this.isLoading,
    required this.onCompleteProfile,
    required this.onExploreLearning,
    required this.onSeeEvents,
    required this.onOpenEvent,
    required this.onExploreJobs,
    required this.onOpenJob,
    required this.onJobs,
    required this.onCommunity,
    required this.onAgents,
    required this.onTakeTour,
    this.onBuildResume,
    this.onJobScout,
    this.onResumeBuilder,
  });

  final Widget header;
  final HomeData? data;
  final int percent;
  final bool isLoading;
  final VoidCallback onCompleteProfile;
  final VoidCallback onExploreLearning;
  final VoidCallback onSeeEvents;
  final ValueChanged<HomeEvent> onOpenEvent;
  final void Function({required bool isFeatured}) onExploreJobs;
  final ValueChanged<Job> onOpenJob;
  final VoidCallback onJobs;
  final VoidCallback onCommunity;
  final VoidCallback onAgents;
  final VoidCallback onTakeTour;
  final VoidCallback? onBuildResume;
  final VoidCallback? onJobScout;
  final VoidCallback? onResumeBuilder;

  Widget _jobs(HomeData home) {
    if (percent <= kHomeStatsMaxPercent) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.section,
          AppSpacing.gutter,
          0,
        ),
        child: HomeStatsCard(data: home),
      );
    }
    final isFeatured =
        percent >= kProfileStrongPercent && home.featuredJobs.isNotEmpty;
    return HomeJobsStrip(
      title: isFeatured ? 'Featured jobs' : 'Latest jobs',
      jobs: isFeatured ? home.featuredJobs : home.latestJobs,
      onExplore: () => onExploreJobs(isFeatured: isFeatured),
      onOpen: onOpenJob,
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = data;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHero(
            header: header,
            card: home == null && isLoading
                ? const ProfileCardSkeleton()
                : ProfileCompletionCard(
                    percent: percent,
                    onCompleteProfile: onCompleteProfile,
                    onExploreLearning: onExploreLearning,
                    onBuildResume: onBuildResume,
                  ),
          ),
          if (home == null && isLoading)
            const HomeStripsSkeleton()
          else if (home != null) ...[
            HomeEventsStrip(
              events: home.events,
              onSeeAll: onSeeEvents,
              onOpen: onOpenEvent,
            ),
            _jobs(home),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              0,
            ),
            child: QuickActions(
              openRoles: home?.totalJobs ?? 0,
              onJobs: onJobs,
              onLearn: onExploreLearning,
              onCommunity: onCommunity,
              onAgents: onAgents,
              onJobScout: onJobScout,
              onResumeBuilder: onResumeBuilder,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.section,
              AppSpacing.gutter,
              0,
            ),
            child: FoundersBanner(onTakeTour: onTakeTour),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.lg,
              AppSpacing.gutter,
              _kBottomClearance,
            ),
            child: MoonlightingNote(),
          ),
        ],
      ),
    );
  }
}
