import 'package:intl/intl.dart';

import 'event_media.dart';
import 'event_session.dart';
import '../common/html_text.dart';
import 'learning_listing.dart';
import 'listing_pricing.dart';

const String _modeOpenCalendar = 'open-calendar';
const String _modeOneTime = 'one-time';
const String _oneOnOne = '1on1';
const int _singleRegistrationIndex = 0;
const Map<String, String> _categoryLabels = {
  'expert': 'Connect with experts',
  'live': 'Learn Live',
  'brand': 'Build Your Brand',
};

/// A listing opened from the Learn tab (web: `handle_get_event_details`).
/// External events are wrapped with [EventDetail.fromListing] and have no
/// sessions of their own.
class EventDetail {
  const EventDetail({
    required this.title,
    required this.pricing,
    this.listingId = 0,
    this.slug = '',
    this.description = '',
    this.audience = '',
    this.category = '',
    this.offeringType = '',
    this.format = '',
    this.coverImage = '',
    this.partner = '',
    this.mode = '',
    this.scheduleText = '',
    this.duration = '',
    this.sessions = const [],
    this.spotsLeft = 0,
    this.isFullyBooked = false,
    this.isRegistered = false,
    this.isExternal = false,
    this.registrationUrl = '',
    this.questions = const [],
    this.media = const EventMedia(),
  });

  factory EventDetail.fromJson(Map<String, dynamic> data) {
    final schedule = data['schedule'] as Map<String, dynamic>?;
    final mode = (schedule?['mode'] ?? '') as String;
    final registered = (data['registration_detail'] as List? ?? const [])
        .whereType<num>()
        .map((n) => n.toInt())
        .toList();
    final sessions = EventSession.upcomingFromSchedule(
      schedule,
      registered: registered,
    );
    final availability = data['availability'] as Map<String, dynamic>?;
    final spots = mode == _modeOpenCalendar
        ? sessions.fold<int>(0, (sum, s) => sum + s.spotsLeft)
        : (availability?['spots_remaining'] as num?)?.toInt() ?? 0;
    return EventDetail(
      listingId: (data['listing_id'] as num?)?.toInt() ?? 0,
      slug: (data['slug'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      description: htmlToPlainText((data['description'] ?? '') as String),
      audience: (data['target_audience'] ?? '') as String,
      category: _categoryLabels[data['category']] ?? '',
      offeringType: (data['offering_type'] ?? '') as String,
      format: (data['format'] ?? '') as String,
      coverImage: _coverImage(data['media']),
      partner:
          ((data['partner'] as Map<String, dynamic>?)?['company_name'] ?? '')
              as String,
      pricing: ListingPricing.fromJson(
        data['pricing'] as Map<String, dynamic>?,
      ),
      mode: mode,
      duration: (schedule?['session_timing'] ?? '') as String,
      sessions: sessions,
      spotsLeft: spots,
      isFullyBooked: availability?['is_fully_booked'] == true,
      isRegistered:
          mode != _modeOpenCalendar &&
          registered.contains(_singleRegistrationIndex),
      questions: data['show_chatbot_question'] == true
          ? (data['questions'] as List? ?? const [])
                .whereType<String>()
                .where((q) => q.trim().isNotEmpty)
                .toList()
          : const [],
      media: EventMedia.fromJson(data['media']),
    );
  }

  factory EventDetail.fromListing(LearningListing listing) => EventDetail(
    title: listing.title,
    description: listing.summary,
    pricing: listing.pricing,
    coverImage: listing.coverImage,
    scheduleText: listing.scheduleLabel,
    isExternal: true,
    registrationUrl: listing.registrationUrl,
  );

  final int listingId;
  final String slug;
  final String title;
  final String description;
  final String audience;
  final String category;
  final String offeringType;
  final String format;
  final String coverImage;
  final String partner;
  final ListingPricing pricing;

  /// `one-time`, `recurring` or `open-calendar`.
  final String mode;

  /// Human schedule of an external event, e.g. "Every Thursday".
  final String scheduleText;
  final String duration;
  final List<EventSession> sessions;
  final int spotsLeft;
  final bool isFullyBooked;
  final bool isRegistered;
  final bool isExternal;
  final String registrationUrl;

  /// Registration chat questions (web: `show_chatbot_question` + `questions`).
  final List<String> questions;

  /// Images, videos and attachments (web: the Media Library section).
  final EventMedia media;

  bool get hasQuestions => questions.isNotEmpty;

  bool get isOpenCalendar => mode == _modeOpenCalendar;

  bool get isOneTime => mode == _modeOneTime;

  bool get isOneOnOne => offeringType == _oneOnOne;

  /// Registration has closed: every session has started.
  bool get hasEnded => !isExternal && sessions.isEmpty;

  /// Whether the seat count is meaningful (not for 1:1 or external).
  bool get showsSpots => !isOneOnOne && !isExternal;

  String get offeringLabel => isOneOnOne ? '1:1' : 'Cohort';

  /// "11 Nov" for the next session, or the schedule text for external events.
  String get startLabel {
    if (isExternal) return scheduleText;
    if (sessions.isEmpty) return '-';
    return DateFormat('d MMM').format(DateTime.parse(sessions.first.date));
  }

  /// Only one-time events publish a duration.
  String get durationLabel => isOneTime && duration.isNotEmpty ? duration : '-';

  static String _coverImage(dynamic media) {
    final cover = (media as Map<String, dynamic>?)?['cover_image'];
    return cover is String && !cover.endsWith('/') ? cover : '';
  }
}
