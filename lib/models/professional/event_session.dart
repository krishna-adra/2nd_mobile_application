import 'session_time.dart';

const String _defaultZone = 'UTC';
const String _istLabel = 'IST';

/// One bookable session or slot of a listing (web: `sanitizeSession` +
/// `enrichSession`). One-time, recurring and open-calendar schedules all map
/// to this shape.
class EventSession {
  const EventSession({
    required this.index,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.zone,
    required this.startUtc,
    this.title = '',
    this.description = '',
    this.cohortSize = 0,
    this.currentRegistrations = 0,
    this.isBooked = false,
  });

  /// [json] is a slot, session or the one-time schedule itself.
  /// [registered] is the listing's `registration_detail` list of slot indexes.
  factory EventSession.fromJson(
    Map<String, dynamic> json, {
    List<int> registered = const [],
  }) {
    final date = (json['date'] ?? json['start_date'] ?? '') as String;
    final startTime = SessionTime.sanitize(
      (json['start_time'] ?? json['time'] ?? '') as String,
    );
    final zone = (json['timezone'] as String?) ?? _defaultZone;
    final index = ((json['slot_index'] ?? json['index']) as num?)?.toInt() ?? 0;
    return EventSession(
      index: index,
      date: date,
      startTime: startTime,
      endTime: SessionTime.sanitize(json['end_time'] as String?),
      zone: zone,
      startUtc: SessionTime.toUtc(date, startTime, zone),
      title: ((json['session_title'] ?? json['title'] ?? '') as String),
      description:
          ((json['session_description'] ?? json['description'] ?? '')
              as String),
      cohortSize: (json['cohort_size'] as num?)?.toInt() ?? 0,
      currentRegistrations:
          (json['current_registrations'] as num?)?.toInt() ?? 0,
      isBooked: registered.contains(index),
    );
  }

  /// Upcoming sessions of a schedule, earliest first (web: `mode === "one-time"
  /// ? [schedule] : sessions || slots`, then dropping sessions already started).
  static List<EventSession> upcomingFromSchedule(
    Map<String, dynamic>? schedule, {
    List<int> registered = const [],
    DateTime? now,
  }) {
    if (schedule == null) return const [];
    final raw = schedule['mode'] == 'one-time'
        ? [schedule]
        : (schedule['sessions'] ?? schedule['slots']) as List? ?? const [];
    final cutoff = now ?? DateTime.now().toUtc();
    return raw
        .whereType<Map<String, dynamic>>()
        .map((s) => EventSession.fromJson(s, registered: registered))
        .where((s) => s.date.isNotEmpty && s.startUtc.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.startUtc.compareTo(b.startUtc));
  }

  final int index;
  final String date;
  final String startTime;
  final String endTime;
  final String zone;
  final DateTime startUtc;
  final String title;
  final String description;
  final int cohortSize;
  final int currentRegistrations;
  final bool isBooked;

  bool get isFullyBooked => currentRegistrations >= cohortSize;

  int get spotsLeft => cohortSize - currentRegistrations;

  String get istStart =>
      SessionTime.dateTimeLabel(startUtc, SessionTime.ist, _istLabel);

  String get estStart => SessionTime.dateTimeLabel(
    startUtc,
    SessionTime.eastern,
    SessionTime.easternAbbreviation(startUtc),
  );

  String get istTime =>
      SessionTime.timeLabel(startUtc, SessionTime.ist, _istLabel);

  String get estTime => SessionTime.timeLabel(
    startUtc,
    SessionTime.eastern,
    SessionTime.easternAbbreviation(startUtc),
  );
}
