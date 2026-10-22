import 'event_session.dart';
import 'listing_pricing.dart';
import 'session_time.dart';

const String _externalSource = 'external';
const String _oneTimeEvent = 'One-Time Event';
const String _freeEventType = 'free';
const Map<String, String> _zoneLabels = {
  'IST - Indian Standard Time (India)': 'IST',
  'UTC': 'UTC',
  'EST/EDT - Eastern Time (US)': 'EST',
};

/// A card in the Learn marketplace: an internal listing (slug, bookable here)
/// or an external Luma event (registered on the website).
class LearningListing {
  const LearningListing({
    required this.id,
    required this.title,
    required this.pricing,
    this.summary = '',
    this.scheduleLabel = '',
    this.coverImage = '',
    this.slug,
    this.isExternal = false,
    this.registrationUrl = '',
    this.nextStart,
    this.isAvailable = true,
  });

  /// A listing from `/get_marketplace` (categories and featured cards).
  factory LearningListing.fromMarketplace(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final isExternal = json['source'] == _externalSource;
    final schedule = json['schedule'] as Map<String, dynamic>?;
    final sessions = isExternal
        ? const <EventSession>[]
        : EventSession.upcomingFromSchedule(schedule, now: now);
    final eventStart = SessionTime.parseEventDateTime(
      schedule?['event_date_time'] as String?,
    );
    final isOneTime = schedule?['recurring_type'] == _oneTimeEvent;
    final available = isExternal
        ? !isOneTime ||
              !SessionTime.isEventFinished(
                eventStart,
                now ?? DateTime.now().toUtc(),
              )
        : sessions.isNotEmpty;
    return LearningListing(
      id: '${isExternal ? 'external' : 'listing'}-${json['listing_id']}',
      title: (json['title'] ?? '') as String,
      summary: (json['short_description'] ?? '') as String,
      scheduleLabel: (json['schedule_detail'] ?? '') as String,
      coverImage: (json['cover_image'] ?? '') as String,
      slug: json['event_slug'] as String?,
      pricing: ListingPricing.fromJson(
        json['pricing'] as Map<String, dynamic>?,
      ),
      isExternal: isExternal,
      registrationUrl: (json['external_url'] ?? '') as String,
      nextStart: isExternal
          ? (isOneTime ? eventStart : null)
          : (sessions.isEmpty ? null : sessions.first.startUtc),
      isAvailable: available,
    );
  }

  /// An external event from `/get_training_data`.
  factory LearningListing.fromTraining(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final isOneTime = json['recurring_type'] == _oneTimeEvent;
    final start = SessionTime.parseEventDateTime(
      json['event_date_time'] as String?,
    );
    final zone = _zoneLabels[json['time_zone']] ?? '';
    final label = isOneTime && start != null
        ? '${SessionTime.eventDateLabel(start)} $zone'.trim()
        : (json['recurring_time'] ?? '') as String;
    return LearningListing(
      id: 'training-${json['id']}',
      title: (json['title'] ?? '') as String,
      summary: (json['title_description'] ?? '') as String,
      scheduleLabel: label,
      coverImage: (json['image'] ?? '') as String,
      pricing: ListingPricing.external(
        isFree: json['type_of_event'] == _freeEventType,
        inr: json['razorpay_amount'],
        usd: json['stripe_amount'],
      ),
      isExternal: true,
      registrationUrl: (json['registration_link'] ?? '') as String,
      nextStart: isOneTime ? start : null,
      isAvailable:
          !isOneTime ||
          !SessionTime.isEventFinished(start, now ?? DateTime.now().toUtc()),
    );
  }

  final String id;
  final String title;
  final ListingPricing pricing;
  final String summary;
  final String scheduleLabel;
  final String coverImage;

  /// Slug used to open an internal listing; null for external events.
  final String? slug;
  final bool isExternal;
  final String registrationUrl;

  /// Earliest upcoming start, null for recurring external events.
  final DateTime? nextStart;

  /// False once every session has started.
  final bool isAvailable;

  /// Earliest first; undated (recurring external) events go last.
  static int compareByStart(LearningListing a, LearningListing b) {
    final x = a.nextStart;
    final y = b.nextStart;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  }
}
