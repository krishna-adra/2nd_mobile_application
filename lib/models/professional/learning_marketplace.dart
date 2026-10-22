import 'learning_listing.dart';
import 'learning_post.dart';
import 'learning_resource.dart';

const String _expertKey = 'expert';
const String _liveKey = 'live';

/// Everything the Learn tab shows, built from `/get_marketplace` plus the
/// external events of `/get_training_data` (web: the learning page).
class LearningMarketplace {
  const LearningMarketplace({
    this.featured = const [],
    this.experts = const [],
    this.live = const [],
    this.recordings = const [],
    this.resources = const [],
    this.perspectives = const [],
  });

  /// [data] is the marketplace `data` map, [trainingEvents] the raw external
  /// events. Listings with no upcoming session are dropped, as on the web.
  factory LearningMarketplace.fromJson(
    Map<String, dynamic> data, {
    List<Map<String, dynamic>> trainingEvents = const [],
  }) {
    final categories = data['categories'] as Map<String, dynamic>? ?? const {};
    final featured =
        data['featured_listings'] as Map<String, dynamic>? ?? const {};
    final onDemand = data['on_demand'] as Map<String, dynamic>? ?? const {};
    final external = _groupExternal(trainingEvents);

    return LearningMarketplace(
      featured: [
        for (final key in const ['main_card', 'pinned', 'side_card'])
          ?_featuredCard(featured[key]),
      ],
      experts: _merge(categories[_expertKey], external[_expertKey]),
      live: _merge(categories[_liveKey], external[_liveKey]),
      recordings: _list(onDemand['recordings'])
          .map(LearningPost.fromJson)
          .toList(),
      resources: _list(onDemand['resources'])
          .map(LearningResource.fromJson)
          .where((r) => !r.isTestEntry)
          .toList(),
      perspectives: _list(data['perspectives'])
          .map(LearningPost.fromJson)
          .toList(),
    );
  }

  final List<LearningListing> featured;
  final List<LearningListing> experts;
  final List<LearningListing> live;
  final List<LearningPost> recordings;
  final List<LearningResource> resources;
  final List<LearningPost> perspectives;

  static List<Map<String, dynamic>> _list(dynamic raw) =>
      (raw as List? ?? const []).whereType<Map<String, dynamic>>().toList();

  static LearningListing? _featuredCard(dynamic raw) {
    if (raw is! Map<String, dynamic> || raw.isEmpty) return null;
    final listing = LearningListing.fromMarketplace(raw);
    return listing.isAvailable ? listing : null;
  }

  static Map<String, List<LearningListing>> _groupExternal(
    List<Map<String, dynamic>> events,
  ) {
    final groups = <String, List<LearningListing>>{};
    for (final event in events) {
      final listing = LearningListing.fromTraining(event);
      if (!listing.isAvailable) continue;
      groups.putIfAbsent('${event['program_level']}', () => []).add(listing);
    }
    return groups;
  }

  static List<LearningListing> _merge(
    dynamic category,
    List<LearningListing>? external,
  ) {
    final internal = _list((category as Map<String, dynamic>?)?['listings'])
        .map(LearningListing.fromMarketplace)
        .where((l) => l.isAvailable);
    return [...internal, ...?external]..sort(LearningListing.compareByStart);
  }
}
