import '../../models/professional/event_detail.dart';
import '../../models/professional/learning_marketplace.dart';
import '../../models/professional/learning_post.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import 'learning_response.dart';

const int _firstPage = 1;

/// Learn tab data and event registration (web: `services/professional`).
class LearningService {
  LearningService(this._api);

  final ApiClient _api;

  /// `/get_marketplace` plus the external events of `/get_training_data`.
  Future<LearningMarketplace> fetchMarketplace() async {
    final responses = await Future.wait([
      _api.get(ApiEndpoints.getMarketplace),
      _api.get(ApiEndpoints.getTrainingData),
    ]);
    final market = responses[0].requireData();
    final training = responses[1].requireData();
    final events =
        ((training as Map<String, dynamic>?)?['data'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList();
    return LearningMarketplace.fromJson(
      market as Map<String, dynamic>,
      trainingEvents: events,
    );
  }

  /// `/get_listing_view` for the event detail and booking pages.
  Future<EventDetail> fetchEventDetail(
    String slug, {
    required String pageFrom,
  }) async {
    final res = await _api.post(
      ApiEndpoints.getListingView,
      body: {'slug': slug, 'page_from': pageFrom},
    );
    return EventDetail.fromJson(res.requireData() as Map<String, dynamic>);
  }

  /// `/professional_community`: the full on-demand video list.
  Future<List<LearningPost>> fetchOnDemand() async {
    final res = await _api.post(
      ApiEndpoints.professionalCommunity,
      body: {'page_number': _firstPage},
    );
    final data = res.requireData() as List? ?? const [];
    final posts = data.isEmpty
        ? const []
        : (data.first as Map<String, dynamic>)['posts'] as List? ?? const [];
    return posts
        .whereType<Map<String, dynamic>>()
        .map(LearningPost.fromJson)
        .toList();
  }

  /// `/register_for_listing`. Returns the hosted payment URL for paid
  /// listings, or null when the seat is confirmed straight away.
  Future<String?> register(Map<String, dynamic> payload) async {
    final res = await _api.post(ApiEndpoints.registerForListing, body: payload);
    final data = res.requireData();
    final url = data is Map<String, dynamic> ? data['url'] as String? : null;
    return (url == null || url.isEmpty) ? null : url;
  }

  /// `/store_chat_answers`: saves the registration chat. [chats] are the
  /// `{message_from, message}` entries in the order they were shown.
  Future<void> storeChatAnswers({
    required int listingId,
    required String slug,
    required List<Map<String, String>> chats,
  }) async {
    final res = await _api.post(
      ApiEndpoints.storeChatAnswers,
      body: {'listing_id': listingId, 'slug': slug, 'chats': chats},
    );
    res.requireData();
  }

  /// `/chatbot_events_opened`: analytics ping when Register is tapped.
  /// Failures are ignored, as on the web.
  Future<void> notifyChatbotOpened(int listingId) async {
    try {
      await _api.post(
        ApiEndpoints.chatbotEventsOpened,
        body: {'event_type': 'internal', 'id': listingId},
      );
    } on ApiException {
      return;
    }
  }

  /// `/update_partner_view_count`: counts a resource "Read more" view.
  /// Failures are ignored, as on the web.
  Future<void> countResourceView(int resourceId) async {
    try {
      await _api.post(
        ApiEndpoints.updatePartnerViewCount,
        body: {'partner_id': resourceId},
      );
    } on ApiException {
      return;
    }
  }

  /// `/sso`: exchanges the Discourse `sso` and `sig` for the community login
  /// address, or null when the backend gave none (web: `get_discourse_url`).
  Future<String?> fetchDiscourseUrl({
    required String sso,
    required String sig,
    required String email,
  }) async {
    final res = await _api.get(
      ApiEndpoints.discourseSso,
      query: {'sso': sso, 'sig': sig, 'email_id': email},
    );
    final data = res.requireData();
    final url = data is Map<String, dynamic>
        ? data['redirect_url'] as String?
        : null;
    return (url == null || url.isEmpty) ? null : url;
  }
}
