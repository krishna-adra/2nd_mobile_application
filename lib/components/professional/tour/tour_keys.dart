import 'package:flutter/widgets.dart';

/// Keys of the widgets the guided tours point at. Each is attached to exactly
/// one widget (the web uses element ids like `#professional_nav_jobs_link`).
/// The professional and employer shells never show together, so the avatar
/// key is shared.
abstract final class TourKeys {
  static final accountMenu = GlobalKey(debugLabel: 'tour_account_menu');
  static final navLearn = GlobalKey(debugLabel: 'tour_nav_learn');
  static final community = GlobalKey(debugLabel: 'tour_community');
  static final navJobs = GlobalKey(debugLabel: 'tour_nav_jobs');
  static final profileResume = GlobalKey(debugLabel: 'tour_profile_resume');
  static final profilePreferences = GlobalKey(
    debugLabel: 'tour_profile_preferences',
  );
  static final navApplicants = GlobalKey(debugLabel: 'tour_nav_applicants');
  static final navPool = GlobalKey(debugLabel: 'tour_nav_pool');
  static final postJob = GlobalKey(debugLabel: 'tour_post_job');
  static final poolCard = GlobalKey(debugLabel: 'tour_pool_card');
  static final poolInvite = GlobalKey(debugLabel: 'tour_pool_invite');
  static final poolSearch = GlobalKey(debugLabel: 'tour_pool_search');

  /// The key for a `target` id from a tour JSON, or null for the centred step.
  static GlobalKey? byId(String id) => switch (id) {
    'account_menu' => accountMenu,
    'nav_learn' => navLearn,
    'community' => community,
    'nav_jobs' => navJobs,
    'profile_resume' => profileResume,
    'profile_preferences' => profilePreferences,
    'nav_applicants' => navApplicants,
    'nav_pool' => navPool,
    'post_job' => postJob,
    'pool_card' => poolCard,
    'pool_invite' => poolInvite,
    'pool_search' => poolSearch,
    _ => null,
  };
}
