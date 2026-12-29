import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/common/cards/surface_card.dart';
import '../../../components/common/skeleton/profile_skeleton.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../components/professional/profile/private_details_card.dart';
import '../../../components/professional/profile/profile_details_list.dart';
import '../../../components/professional/profile/profile_header_card.dart';
import '../../../components/professional/profile/profile_strength_bar.dart';
import '../../../components/professional/profile/profile_top_bar.dart';
import '../../../components/professional/profile/profile_video_sheet.dart';
import '../../../components/professional/profile/resume_card.dart';
import '../../../components/professional/profile/resume_tabs.dart';
import '../../../components/professional/tour/tour_keys.dart';
import '../../../components/professional/tour/tour_gate.dart';
import '../../../components/professional/tour/tour_tab_visibility.dart';
import '../../../json/professional/tour_json.dart';
import '../../../models/common/user_summary.dart';
import '../../../models/professional/professional_plan.dart';
import '../../../models/professional/profile_data.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/common/user_store.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../store/professional/profile_overlay_store.dart';
import '../../../store/professional/profile_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../common/app_routes.dart';
import '../../common/offline/offline_view.dart';
import 'profile_file_actions.dart';
import 'profile_routes.dart';

bool _hasProfile(ProfileStore store) => store.profile != null;

/// Applied and saved totals for the header card; null until each list loaded.
(int?, int?) _jobCounts(JobsStore jobs) {
  int? countOf(JobsTab tab) {
    final list = jobs.listOf(tab);
    return list.hasLoaded ? list.totalCount : null;
  }

  return (countOf(JobsTab.applied), countOf(JobsTab.saved));
}

const double _kCardGap = 12;
const double _kStrengthPadding = 18;

/// Profile ("Me") tab: header card, profile strength, resume and the list of
/// profile sections.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TabRevisit {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileStore>().load();
      final jobs = context.read<JobsStore>();
      jobs.load(JobsTab.applied);
      jobs.load(JobsTab.saved);
    });
  }

  /// Back on the tab: the profile loads again with the skeleton, and the
  /// applied and saved counts are read again.
  @override
  void onTabRevisit() {
    context.read<ProfileStore>().resetAndLoad();
    final jobs = context.read<JobsStore>();
    jobs.refresh(JobsTab.applied);
    jobs.refresh(JobsTab.saved);
  }

  Widget _content(ProfileData profile, ProfileStore store) {
    // Only the two totals matter here, not every change to the Jobs lists.
    final (appliedCount, savedCount) = context.select<JobsStore, (int?, int?)>(
      _jobCounts,
    );
    final summary = context.select<UserStore, UserSummary?>((u) => u.summary);
    return AppRefresh(
      onRefresh: store.refresh,
      failure: () => store.error,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xxs,
          AppSpacing.gutter,
          AppSpacing.xl,
        ),
        children: [
          ProfileHeaderCard(
            profile: profile,
            plan: ProfessionalPlan.fromSources(summary: summary),
            appliedCount: appliedCount,
            savedCount: savedCount,
            onChangePhoto: () =>
                ProfileFileActions.changePhoto(context, profile),
            onUpgrade: () => Navigator.pushNamed(context, AppRoutes.pricing),
            onEditProfile: () =>
                Navigator.pushNamed(context, ProfileRoutes.personalDetails),
          ),
          const SizedBox(height: _kCardGap),
          SurfaceCard(
            padding: const EdgeInsets.all(_kStrengthPadding),
            child: ProfileStrengthBar(
              percent: profile.profilePercentage,
              hint: profile.nextStepHint,
            ),
          ),
          const SizedBox(height: _kCardGap),
          ResumeTabs(
            key: TourKeys.profileResume,
            original: ResumeCard(
              profile: profile,
              isBusy: store.isSaving,
              isParsing: store.isBusy(ProfileBusyKeys.resumeUpload),
              isDeleting: store.isBusy(ProfileBusyKeys.resume),
              onView: () => ProfileFileActions.viewResume(context, profile),
              onDownload: () =>
                  ProfileFileActions.downloadResume(context, profile),
              onOpenConverter: () => openUrl(context, kResumeConvertUrl),
              onUpload: () => ProfileFileActions.uploadResume(context, profile),
              onDelete: () => ProfileFileActions.deleteResume(context),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          Semantics(
            header: true,
            child: Text(
              'Your details',
              style: AppText.titleMedium.copyWith(height: 1.3),
            ),
          ),
          const SizedBox(height: _kCardGap),
          ProfileDetailsList(
            profile: profile,
            onVideo: () => ProfileFileActions.manageVideo(context, profile),
          ),
          if (store.isBusy(ProfileBusyKeys.videoUpload))
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: Text(kVideoUploading, style: AppText.bodySmall),
            ),
          const SizedBox(height: _kCardGap),
          const PrivateDetailsCard(),
        ],
      ),
    );
  }

  Widget _body(ProfileStore store) {
    final profile = store.profile;
    if (profile != null) {
      return Column(
        children: [
          if (store.isSaving) const LinearProgressIndicator(minHeight: 3),
          Expanded(child: _content(profile, store)),
        ],
      );
    }
    if (store.isOffline) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: OfflineView(onRetry: store.refresh),
      );
    }
    if (store.error != null) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: LoadErrorView(message: store.error!, onRetry: store.refresh),
      );
    }
    return const ProfileSkeleton();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileStore>();
    return ColoredBox(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            ProfileTopBar(onSettings: () => Scaffold.of(context).openDrawer()),
            Expanded(child: _body(store)),
            TourGate<ProfileStore>(
              flag: kShowProfileTourKey,
              isShowing: professionalTabShowing(MainTab.profile),
              isBlocked: context.select<ProfileOverlayStore?, bool>(
                (overlay) => overlay?.isActive ?? false,
              ),
              hasData: _hasProfile,
              steps: context.read<TourJson>().profile,
              onFinish: context.read<TourStore>().clearProfile,
            ),
          ],
        ),
      ),
    );
  }
}
