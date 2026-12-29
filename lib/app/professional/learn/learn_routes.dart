import '../../../models/professional/community_sso.dart';

import 'package:flutter/widgets.dart';

import '../../../models/professional/learning_listing.dart';
import '../../common/app_routes.dart';
import '../community/community_screen.dart';
import '../help/help_screen.dart';
import '../pricing/pricing_screen.dart';
import 'book_pay_screen.dart';
import 'event_detail_screen.dart';
import 'on_demand_screen.dart';

/// Route names for the learning detail pages.
abstract final class LearnRoutes {
  /// Full on-demand video list.
  static const onDemand = '/learn/on-demand';

  /// Listing detail; argument: the tapped [LearningListing].
  static const eventDetail = '/learn/event';

  /// Register and pay; argument: the listing slug (`String`).
  static const bookPay = '/learn/event/book';
}

/// Routes owned by Learn, Community, Pricing and Help.
/// Returns null when [settings] is not one of them.
Widget? buildLearnRoute(RouteSettings settings) => switch (settings.name) {
  LearnRoutes.onDemand => const OnDemandScreen(),
  LearnRoutes.eventDetail => EventDetailScreen(
    listing: settings.arguments as LearningListing,
  ),
  LearnRoutes.bookPay => BookPayScreen(slug: settings.arguments as String),
  AppRoutes.community => CommunityScreen(
    sso: settings.arguments is CommunitySso
        ? settings.arguments as CommunitySso
        : null,
  ),
  AppRoutes.pricing => const PricingScreen(),
  AppRoutes.help => const HelpScreen(),
  _ => null,
};
